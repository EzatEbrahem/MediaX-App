enum SignUpAuthenticationState{
  initial,
  loading,
  preVerify,
  loaded,
  error
}
enum EmailVerificationState{
  initial,
  loading,
  codeSent,
  verified,
  error
}

enum SignInAuthenticationState{
  initial,
  loading,
  loaded,
  google,
  googleError,
  error
}
enum ResetPasswordAuthenticationState{
  initial,
  loading,
  codeSent,
  verified,
  error
}
enum FingerprintAuthStatus {
  initial,
  loading,
  success,
  failure,
  disabled,
}
enum LocalDataState {
  initial,
  loading,
  stored,
  get,
  clear,
  error
}

enum PostStates {
  initial,
  loading,
  posted,
  edited,
  getByUser,
  getByTag,
  getTagId,
  getAll,
  deleted,
  idle,
  error,
}
enum ViewPostStates {
  initial,
  loading,
  viewed,
  error,
}
enum ImagePostStates{
  initial,
  loading,
  selected,
  removed,
  error,
}
enum LikePostStates{
  initial,
  loading,
  liked,
  unlike,
  error,
}
enum CommentStates {
  initial,
  loading,
  commented,
  getComments,
  reply,
  mainComment,
  error,
}
enum SearchStates{
  initial,
  loading,
  clearSearch,
  getSearchAccount,
  getRecentAccount,
  saveAccount,
  clearAccount,
  removeAccount,
  getRecentTag,
  saveTag,
  clearTag,
  removeTag,
  tag,
  post,
  viewPostsByTag,
  error
}
enum SearchTabType {
  discover,
  accounts,
  tags
}
enum ProfileStates {
  initial,
  loading,
  loaded,
  clear,
  error }

enum ImageProfileStates{
  initial,
  loading,
  selected,
  removed,
  error,
}
enum ImageCoverStates{
  initial,
  loading,
  selected,
  removed,
  error,
}
enum NotificationStatus {
  initial,
  loading,
  sent,
  get,
  read,
  received,
  updated,
  deleted,
  loaded,
  error,
}
enum NotificationType{
  likePost,
  likeComment,
  commentPost,
  mention,
  followRequest,
  followAccepted,
}

enum FollowRequestType{
  pending,
  accepted,
  rejected,
}
enum FollowActionState { initial, loading, success, error }
enum FollowActionType {
  sendRequest,
  cancelRequest,
  acceptRequest,
  rejectRequest,
  unfriend,
  initial,
}
enum ShowPostsFriendUserTabs{
  posts,friends
}

enum LogoutStates{
  initial,
  loading,
  loaded,
  error,
}
enum AccountProvider
{
 email,
 google
}
