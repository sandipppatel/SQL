CREATE PROCEDURE [usp_Get_CallScriptMaster] 
/*
Author		:	Nikita
Created ON.	:	12/1/2016
Description :	CallScriptMaster for individual CallScriptID
Parameter	:	
exec [usp_Get_CallScriptMaster] @CallScriptID=1

*/
 @CallScriptID INT = 0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	IF(@CallScriptID<>0)
		BEGIN
			SELECT csm.CallScriptID
				   ,csm.CallScriptTitle
				   ,csm.CallScriptDescription
				   ,csm.CompanyID
			FROM CallScriptMaster csm WITH (NOLOCK)
					--left join CallScriptScreenMaster cssm with (nolock) on cssm.CallScriptID=cssm.CallScriptID
			WHERE csm.CallScriptID =@CallScriptID 
			OPTION (RECOMPILE);
			SELECT cssm.CallScriptScreenID
					,cssm.CallScriptID
					,cssm.CallScriptScreenTitle
					,cssm.CallScriptScreenDescription
					,cssm.CallScriptScreenContent
					,cssm.CallScriptScreenConversationText
					,cssm.IsStartUpScreen
			FROM CallScriptScreenMaster cssm WITH (NOLOCK)
			WHERE cssm.CallScriptID =@CallScriptID
			OPTION (RECOMPILE);
		END				
	
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

