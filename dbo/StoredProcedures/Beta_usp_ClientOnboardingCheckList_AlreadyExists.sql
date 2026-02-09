CREATE PROCEDURE [Beta_usp_ClientOnboardingCheckList_AlreadyExists] 
/*--------------------------------------------------------------------------------------------
Author		:	SWETA RANA
Created ON.	:	10/10/2016
Description    :	check whether markup exist 
Parameter	     :	EXEC [dbo].[Beta_usp_ClientMarkup_AlreadyExists] 
----------------------------------------------------------------------------------------------------*/
	@ZipCodeID INT=0,
	@DepartmentID INT=0,
	@OnboardingCheckListMasterID INT =0,
	@ClientID INT =0
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	
		BEGIN
			SELECT CMM.OnboardingCheckListClientMappingTxnID
			FROM OnboardingCheckListClientMappingTxn CMM WITH(NOLOCK)
			WHERE CMM.ClientID = @ClientID 
			AND CMM.ZipCodeID=@ZipCodeID
			AND CMM.OnboardingCheckListMasterID=@OnboardingCheckListMasterID			
			AND CMM.DepartmentID=@DepartmentID
		END

  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

