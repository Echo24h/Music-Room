# openapi_client.api.MusicServiceApi

## Load the API package
```dart
import 'package:openapi_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**musicServiceGetPlaylists**](MusicServiceApi.md#musicservicegetplaylists) | **GET** /v1/users/{user_id}/playlists | 
[**musicServiceGetSong**](MusicServiceApi.md#musicservicegetsong) | **GET** /v1/songs/{id} | 
[**musicServiceGetSongDetail**](MusicServiceApi.md#musicservicegetsongdetail) | **GET** /v1/songs/{id}/detail | 
[**musicServiceGetSongs**](MusicServiceApi.md#musicservicegetsongs) | **GET** /v1/playlists/{playlist_id}/songs | 
[**musicServiceSearchSongs**](MusicServiceApi.md#musicservicesearchsongs) | **GET** /v1/songs/search | 


# **musicServiceGetPlaylists**
> V1GetPlaylistsResponse musicServiceGetPlaylists(userId)



### Example
```dart
import 'package:openapi_client/api.dart';

final api_instance = MusicServiceApi();
final userId = userId_example; // String | 

try {
    final result = api_instance.musicServiceGetPlaylists(userId);
    print(result);
} catch (e) {
    print('Exception when calling MusicServiceApi->musicServiceGetPlaylists: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **userId** | **String**|  | 

### Return type

[**V1GetPlaylistsResponse**](V1GetPlaylistsResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **musicServiceGetSong**
> V1GetSongResponse musicServiceGetSong(id)



### Example
```dart
import 'package:openapi_client/api.dart';

final api_instance = MusicServiceApi();
final id = id_example; // String | 

try {
    final result = api_instance.musicServiceGetSong(id);
    print(result);
} catch (e) {
    print('Exception when calling MusicServiceApi->musicServiceGetSong: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**V1GetSongResponse**](V1GetSongResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **musicServiceGetSongDetail**
> V1GetSongDetailResponse musicServiceGetSongDetail(id)



### Example
```dart
import 'package:openapi_client/api.dart';

final api_instance = MusicServiceApi();
final id = id_example; // String | 

try {
    final result = api_instance.musicServiceGetSongDetail(id);
    print(result);
} catch (e) {
    print('Exception when calling MusicServiceApi->musicServiceGetSongDetail: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**V1GetSongDetailResponse**](V1GetSongDetailResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **musicServiceGetSongs**
> V1GetSongsResponse musicServiceGetSongs(playlistId)



### Example
```dart
import 'package:openapi_client/api.dart';

final api_instance = MusicServiceApi();
final playlistId = playlistId_example; // String | 

try {
    final result = api_instance.musicServiceGetSongs(playlistId);
    print(result);
} catch (e) {
    print('Exception when calling MusicServiceApi->musicServiceGetSongs: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **playlistId** | **String**|  | 

### Return type

[**V1GetSongsResponse**](V1GetSongsResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **musicServiceSearchSongs**
> V1SearchSongsResponse musicServiceSearchSongs(query)



### Example
```dart
import 'package:openapi_client/api.dart';

final api_instance = MusicServiceApi();
final query = query_example; // String | 

try {
    final result = api_instance.musicServiceSearchSongs(query);
    print(result);
} catch (e) {
    print('Exception when calling MusicServiceApi->musicServiceSearchSongs: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **query** | **String**|  | [optional] 

### Return type

[**V1SearchSongsResponse**](V1SearchSongsResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

