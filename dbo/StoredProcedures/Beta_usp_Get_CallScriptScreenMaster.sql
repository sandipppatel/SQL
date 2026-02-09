



CREATE PROCEDURE [Beta_usp_Get_CallScriptScreenMaster] 
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	--Description :	CallScriptScreenMaster for individual CallScript and CallScriptScreenId
	--Parameter	:	
	--exec [usp_Get_CallScriptScreenMaster] @CallScriptID=1
	--exec [usp_Get_CallScriptScreenMaster] @CallScriptScreenID=21  
-- =============================================
	@CompanyID tinyint=1
	,@CallScriptID INT = 0
	,@CallScriptScreenID int=0
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON

	IF(@CallScriptID<>0)
		BEGIN
			select cssm.CallScriptScreenID
				    ,cssm.CallScriptID
				    ,cssm.CallScriptScreenTitle
				    ,cssm.CallScriptScreenDescription
				    ,cssm.CallScriptScreenContent
				    ,cssm.CallScriptScreenConversationText
				    ,cssm.IsStartUpScreen
					,csss.AgreeScreenSequence
					,csss.CallScriptScreenSequenceID
					,csss.DisagreeScreenSequence
				from CallScriptScreenMaster cssm with (nolock)
					left join CallScriptScreenSequence csss with (nolock) on csss.CallScriptScreenID=cssm.CallScriptScreenID
			where cssm.CompanyID=@CompanyID
			AND	 cssm.CallScriptID =@CallScriptID 
		END				
	IF(@CallScriptScreenID<>0)
		BEGIN
			 Select cssm.CallScriptScreenID
				    ,cssm.CallScriptID
				    ,cssm.CallScriptScreenTitle
				    ,cssm.CallScriptScreenDescription
				    ,cssm.CallScriptScreenContent
				    ,cssm.CallScriptScreenConversationText
				    ,cssm.IsStartUpScreen
					,csss.AgreeScreenSequence
					,csss.CallScriptScreenSequenceID
					,csss.DisagreeScreenSequence
				from CallScriptScreenMaster cssm with (nolock)
					left join CallScriptScreenSequence csss with (nolock) on csss.CallScriptScreenID=cssm.CallScriptScreenID
			where cssm.CompanyID=@CompanyID
			AND	 cssm.CallScriptScreenID= @CallScriptScreenID
		END	
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

