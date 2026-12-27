require 'sinatra/base'
require_relative '../type/list'
require_relative '../type/item_generic'
require_relative 'helpers/list_api_framework'
require_relative 'helpers/api_helpers'

class Api < Sinatra::Base
  register Sinatra::ListApiFramework

  # Above the generated routes so it wins over the generated update. Clearing the template also
  # removes it from the list's items.
  put '/api/lists/:listId' do
    instance = List.get(params['listId'])
    raise ListError::NotFound, "List (#{params['listId']}) Not Found" if instance.nil?
    original_template_id = instance.template
    instance.merge!(get_json_payload(request))
    instance.validate
    instance.save!
    if !original_template_id.nil? && instance.template.nil?
      instance.items.each do |item_id|
        item = ItemGeneric.get(item_id)
        item.remove_template(original_template_id)
        item.save!
      end
    end
    status 200
    body instance.to_schema_object.to_json
  end

  generate_schema_endpoint(:list, 'lists', List)
  generate_schema_endpoint(:get, 'lists', List)
  generate_schema_endpoint(:create, 'lists', List)
  generate_schema_endpoint(:delete, 'lists', List)

  put '/api/lists/:listId/addItem/:itemId' do
    item = ItemGeneric.get(params['itemId'])
    raise ListError::NotFound, "Item (#{params['itemId']}) Not Found" if item.nil?
    list = List.get(params['listId'])
    raise ListError::NotFound, "List (#{params['listId']}) Not Found" if list.nil?
    list.add_item_with_template_ref(item)
    list.save!
    status 200
  end

  put '/api/lists/:listId/removeItem/:itemId' do
    item = ItemGeneric.get(params['itemId'])
    raise ListError::NotFound, "Item (#{params['itemId']}) Not Found" if item.nil?
    list = List.get(params['listId'])
    raise ListError::NotFound, "List (#{params['listId']}) Not Found" if list.nil?
    list.remove_item_with_template_ref(item)
    list.save!
    status 200
  end

  get '/api/lists/:listId/items' do
    list_id = params['listId']
    list = List.get(list_id)
    raise ListError::NotFound, "List (#{list_id}) Not Found" if list.nil?
    item_ids = list.items
    items = ApiHelpers.convert_item_ids_to_items(item_ids)
    if params['since']
      since_body = ApiHelpers.convert_since_format(items, params['since'])
      if since_body['deleted_ids'].length > 0 || since_body['objects'].length > 0
        status 200
        body since_body.to_json
      else
        status 204
        body since_body.to_json
      end
    else
      status 200
      body items.to_json
    end
  end

  post '/api/lists/:listId/items' do
    json = get_json_payload(request)
    list_id = params['listId']
    if !json['id'].nil?
      item = ItemGeneric.get(json['id'])
      raise ListError::BadRequest, "Item with id '#{json['id']}' already exists" if !item.nil?
    end
    item = ItemGeneric.from_schema_object(json)
    list = List.get(list_id)
    raise ListError::NotFound, "List (#{list_id}) Not Found" if list.nil?
    list.add_item_with_template_ref(item)
    list.save!
    status 201
    body item.json.to_json
  end

  put '/api/lists/:listId/items/:itemId' do
    if !params['listId'] || !params['itemId']
      raise ListError::BadRequest, "listId and itemId required"
    end
    list = List.get(params['listId'])
    raise ListError::NotFound, "List (#{params['listId']}) Not Found" if list.nil?
    item = ItemGeneric.get(params['itemId'])
    raise ListError::NotFound, "Item (#{params['itemId']}) Not Found" if item.nil?
    item.merge!(get_json_payload(request))
    item.add_template(list.template) if list.template && (item.templates.nil? || !item.templates.include?(list.template))
    item.validate
    item.save!
    status 200
    body item.to_schema_object.to_json
  end

  post '/api/lists/:listId/actions' do
    json = get_json_payload(request)
    list_id = params['listId']
    list = List.get(list_id)
    raise ListError::NotFound, "List (#{list_id}) Not Found" if list.nil?
    action = Action.new(json)
    action.save!
    list.add_action(action)
    list.save!
    status 201
    body list.json.to_json
  end

end
