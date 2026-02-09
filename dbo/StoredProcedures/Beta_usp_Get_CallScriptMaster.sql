



CREATE PROCEDURE [Beta_usp_Get_CallScriptMaster] 
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	--Description :	CallScriptMaster for individual CallScriptID
	--Parameter	:	
	--exec [usp_Get_CallScriptMaster] @CallScriptID=1
-- =============================================
	@CompanyID tinyint=1
	,@CallScriptID INT = 0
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
			WHERE CompanyID=@CompanyID
				AND	 csm.CallScriptID =@CallScriptID 
			OPTION (RECOMPILE);
			SELECT cssm.CallScriptScreenID
					,cssm.CallScriptID
					,cssm.CallScriptScreenTitle
					,cssm.CallScriptScreenDescription
					,cssm.CallScriptScreenContent
					,cssm.CallScriptScreenConversationText
					,cssm.IsStartUpScreen
			FROM CallScriptScreenMaster cssm WITH (NOLOCK)
			WHERE CompanyID=@CompanyID
				AND	 cssm.CallScriptID =@CallScriptID
			OPTION (RECOMPILE);
		END				
	
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

