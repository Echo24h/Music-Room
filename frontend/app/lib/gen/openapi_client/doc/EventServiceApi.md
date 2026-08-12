# openapi_client.api.EventServiceApi

## Load the API package
```dart
import 'package:openapi_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**eventServiceGetMusicEvent**](EventServiceApi.md#eventservicegetmusicevent) | **GET** /v1/events/{id} | 
[**eventServiceGetMusicEvents**](EventServiceApi.md#eventservicegetmusicevents) | **GET** /v1/users/{user_id}/events | 


# **eventServiceGetMusicEvent**
> V1GetMusicEventResponse eventServiceGetMusicEvent(id)



### Example
```dart
import 'package:openapi_client/api.dart';

final api_instance = EventServiceApi();
final id = id_example; // String | 

try {
    final result = api_instance.eventServiceGetMusicEvent(id);
    print(result);
} catch (e) {
    print('Exception when calling EventServiceApi->eventServiceGetMusicEvent: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**V1GetMusicEventResponse**](V1GetMusicEventResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **eventServiceGetMusicEvents**
> V1GetMusicEventsResponse eventServiceGetMusicEvents(userId)



### Example
```dart
import 'package:openapi_client/api.dart';

final api_instance = EventServiceApi();
final userId = userId_example; // String | 

try {
    final result = api_instance.eventServiceGetMusicEvents(userId);
    print(result);
} catch (e) {
    print('Exception when calling EventServiceApi->eventServiceGetMusicEvents: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **userId** | **String**|  | 

### Return type

[**V1GetMusicEventsResponse**](V1GetMusicEventsResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

