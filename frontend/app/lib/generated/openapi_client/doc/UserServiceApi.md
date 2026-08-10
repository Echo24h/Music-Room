# openapi_client.api.UserServiceApi

## Load the API package
```dart
import 'package:openapi_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**userServiceGetFriend**](UserServiceApi.md#userservicegetfriend) | **GET** /v1/friends/{id} | 
[**userServiceGetFriends**](UserServiceApi.md#userservicegetfriends) | **GET** /v1/users/{user_id}/friends | 
[**userServiceGetUser**](UserServiceApi.md#userservicegetuser) | **GET** /v1/users/{id} | 


# **userServiceGetFriend**
> V1GetFriendResponse userServiceGetFriend(id)



### Example
```dart
import 'package:openapi_client/api.dart';

final api_instance = UserServiceApi();
final id = id_example; // String | 

try {
    final result = api_instance.userServiceGetFriend(id);
    print(result);
} catch (e) {
    print('Exception when calling UserServiceApi->userServiceGetFriend: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**V1GetFriendResponse**](V1GetFriendResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **userServiceGetFriends**
> V1GetFriendsResponse userServiceGetFriends(userId)



### Example
```dart
import 'package:openapi_client/api.dart';

final api_instance = UserServiceApi();
final userId = userId_example; // String | 

try {
    final result = api_instance.userServiceGetFriends(userId);
    print(result);
} catch (e) {
    print('Exception when calling UserServiceApi->userServiceGetFriends: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **userId** | **String**|  | 

### Return type

[**V1GetFriendsResponse**](V1GetFriendsResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **userServiceGetUser**
> V1GetUserResponse userServiceGetUser(id)



### Example
```dart
import 'package:openapi_client/api.dart';

final api_instance = UserServiceApi();
final id = id_example; // String | 

try {
    final result = api_instance.userServiceGetUser(id);
    print(result);
} catch (e) {
    print('Exception when calling UserServiceApi->userServiceGetUser: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**V1GetUserResponse**](V1GetUserResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

