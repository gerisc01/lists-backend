require 'sinatra/base'
require_relative '../minitest_wrapper'
require 'rack/test'
require_relative '../test-api'
require_relative '../../src/type/item'
require_relative '../../src/type/item_group'
require_relative '../../src/type/list'
require_relative '../../src/type/action'
require_relative '../../src/type/template'

class ListApiTest < MinitestWrapper
  include Rack::Test::Methods

  def app
    Api.new
  end

  def setup
    @template = Template.new({'id' => 'i', 'key' => 'k1', 'display_name' => 'd1', 'fields' => [{ 'key' => 'name', 'display_name' => 'Name', 'type' => 'String'}]})
    @item = Item.new({'id' => '1', 'name' => 'One'})
    @item2 = Item.new({'id' => '2', 'name' => 'Two'})
    @group = ItemGroup.new({'id' => 'one', 'name' => 'Group', 'group' => ['2']})
    [ @item, @item2, @group ].each { |i| i.save! }
    @list = List.new({'id' => 'a', 'name' => 'Uno'})
    @list2 = List.new({'id' => 'b', 'name' => 'Dos', 'items' => ['1', '2']})
    [ @list, @list2 ].each { |l| l.save! }
    @action = Action.new({
      'id' => 'a',
      'name' => 'action',
      'steps' => [
        {'type' => 'moveItem', 'fixed_params' => {'to_list' => 'a'}}
      ],
      'inputs' => {
        'item_id' => 'ItemGeneric',
        'from_list' => 'List'
      }
    })
    @action.save!
  end

  def assert_not_found(message)
    assert_equal 404, last_response.status
    assert_equal message, JSON.parse(last_response.body)['message']
  end

  # add item
  def test_add_item
    put('/api/lists/a/addItem/1')
    assert_equal 200, last_response.status
  end

  # remove item
  def test_remove_item
    put('/api/lists/a/removeItem/1')
    assert_equal 200, last_response.status
  end

  # get items from list
  def test_list_get_items
    get '/api/lists/b/items'
    assert_equal 200, last_response.status
    assert_equal [@item.json, @item2.json].to_json, last_response.body
  end

  # A group child IS an ordinary list member, so a list read still carries it — that is
  # what get_related_ids exists for.
  def test_list_get_items_includes_group_children
    List.new({'id' => 'g', 'name' => 'Grouped', 'items' => ['one']}).save!

    get '/api/lists/g/items'

    assert_equal 200, last_response.status
    assert_equal ['one', '2'], JSON.parse(last_response.body).map { |it| it['id'] }
  end

  # Instances belong to no list.
  def test_list_get_items_excludes_instances
    Item.new({'id' => 'run1', 'name' => 'One — Playthrough', 'parent' => '1'}).save!
    parent = Item.get('1')
    parent.json['children'] = ['run1']
    parent.save!

    get '/api/lists/b/items'

    assert_equal 200, last_response.status
    refute_includes JSON.parse(last_response.body).map { |it| it['id'] }, 'run1'
  end

  # A stale client asks for lists that are gone; that's a 404, not a 500.
  def test_list_get_items_for_unknown_list
    get '/api/lists/gone/items'
    assert_equal 404, last_response.status
  end

  # create item on list
  def test_list_create_item
    new_item = {'id' => 'new', 'name' => 'New Item'}
    post('/api/lists/a/items', new_item.to_json, {"Content-Type" => "application/json"})
    assert_equal 201, last_response.status
    last_body = JSON.parse(last_response.body)
    last_body.delete('updated_at')
    # New items are born with the default lifecycle status.
    assert_equal new_item.merge('status' => 'want-to').to_json, last_body.to_json
  end

  def test_list_create_item_failure_existing_id
    post('/api/lists/a/items', @item2.json.to_json, {"Content-Type" => "application/json"})
    assert_equal 400, last_response.status
    assert_equal  "Item with id '2' already exists", JSON.parse(last_response.body)['message']
  end

  def test_list_with_template_create_item
    @list.template = @template
    @list.save!
    new_item = {'id' => 'new', 'name' => 'New Item'}
    post('/api/lists/a/items', new_item.to_json, {"Content-Type" => "application/json"})
    puts "~~~Body~~~"
    puts last_response.body
    assert_equal 201, last_response.status
    assert_equal  'new', JSON.parse(last_response.body)['id']
    assert_equal ['i'], Item.get('new').templates
  end

  def test_list_with_template_update_item
    @list.template = @template
    @list.save!
    put('/api/lists/a/items/1', {'name' => 'New Name'}.to_json, {"Content-Type" => "application/json"})
    assert_equal 200, last_response.status
    assert_equal  '1', JSON.parse(last_response.body)['id']
    assert_equal  'New Name', JSON.parse(last_response.body)['name']
    assert_equal ['i'], Item.get('1').templates
  end

  def test_list_with_template_update_item_fail_template
    @list.template = @template
    @list.save!
    put('/api/lists/a/items/1', {'name' => ''}.to_json, {"Content-Type" => "application/json"})
    assert last_response.status != 200
    assert_nil Item.get('1').templates
  end

  def test_list_create_validation_failure
    post('/api/lists', {}.to_json, {"Content-Type" => "application/json"})
    assert_equal 400, last_response.status
    assert_equal 'Validation Exception', JSON.parse(last_response.body)['type']
  end

  def test_list_update
    put('/api/lists/a', {'name' => 'Renamed'}.to_json, {"Content-Type" => "application/json"})
    assert_equal 200, last_response.status
    assert_equal 'Renamed', List.get('a').name
  end

  def test_list_update_not_found_failure
    put('/api/lists/NOT_FOUND', {'name' => 'Renamed'}.to_json, {"Content-Type" => "application/json"})
    assert_equal 404, last_response.status
  end

  def test_list_update_removing_template_removes_it_from_items
    @list2.template = @template
    @list2.save!
    ['1', '2'].each do |id|
      item = ItemGeneric.get(id)
      item.add_template(@template)
      item.save!
    end
    put('/api/lists/b', {'template' => nil}.to_json, {"Content-Type" => "application/json"})
    assert_equal 200, last_response.status
    assert_nil List.get('b').template
    assert_equal [], Item.get('1').templates
    assert_equal [], Item.get('2').templates
  end

  def test_list_with_template_add_and_remove_item
    @list.template = @template
    @list.save!
    put('/api/lists/a/addItem/2', {"Content-Type" => "application/json"})
    assert_equal 200, last_response.status
    assert last_response.body.empty?
    assert_equal ['i'], Item.get(@item2.id).templates
    put('/api/lists/a/removeItem/2', {"Content-Type" => "application/json"})
    assert_equal 200, last_response.status
    assert last_response.body.empty?
    assert_equal [], Item.get(@item2.id).templates
  end

  # get items from collection, including groups
  def test_collection_get_items
    group_list = List.new({'id' => 'gr_list', 'items' => ['1', 'one']})
    List.stubs(:get).with('gr_list').returns(group_list).once
    collection = Collection.new({'id' => '1', 'lists' => ['gr_list']})
    Collection.stubs(:get).with('1').returns(collection).once

    get('/api/collections/1/listItems')
    assert_equal 200, last_response.status
    assert_equal  [@item.json, @group.json, @item2.json].to_json, last_response.body
  end

  def test_list_add_action
    post('/api/lists/a/actions', @action.json.to_json, {"Content-Type" => "application/json"})
    assert_equal 201, last_response.status
    assert_equal  @list.json.to_json, last_response.body
  end

  def test_unknown_list_failure
    put('/api/lists/NOT_FOUND/addItem/1')
    assert_not_found 'List (NOT_FOUND) Not Found'
    put('/api/lists/NOT_FOUND/removeItem/1')
    assert_not_found 'List (NOT_FOUND) Not Found'
    post('/api/lists/NOT_FOUND/items', {'name' => 'New Item'}.to_json, {"Content-Type" => "application/json"})
    assert_not_found 'List (NOT_FOUND) Not Found'
    put('/api/lists/NOT_FOUND/items/1', {'name' => 'New Name'}.to_json, {"Content-Type" => "application/json"})
    assert_not_found 'List (NOT_FOUND) Not Found'
  end

  def test_unknown_item_failure
    put('/api/lists/a/addItem/NOT_FOUND')
    assert_not_found 'Item (NOT_FOUND) Not Found'
    put('/api/lists/a/removeItem/NOT_FOUND')
    assert_not_found 'Item (NOT_FOUND) Not Found'
    put('/api/lists/a/items/NOT_FOUND', {'name' => 'New Name'}.to_json, {"Content-Type" => "application/json"})
    assert_not_found 'Item (NOT_FOUND) Not Found'
  end

  def test_list_add_action_unknown_list_failure
    post('/api/lists/NOT_FOUND/actions', @action.json.merge('id' => 'b').to_json, {"Content-Type" => "application/json"})
    assert_not_found 'List (NOT_FOUND) Not Found'
    assert_equal ['a'], Action.list.map(&:id)
  end

end
