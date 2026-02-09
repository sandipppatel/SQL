

CREATE PROCEDURE [dbo].[Beta_usp_IU_RangamCaresSurveyEmailTxn] 
/*
Author		:	SwetaRana
Created ON.	:	11-10-2019
Description :	Insert/Update Rangam Cares Survey Email Txn
Parameter	:	exec [Beta_usp_IU_RangamCaresSurveyEmailTxn]  2254347,39,1			
				
*/
(
@EmailToCandidateID INT=0,
@CaseMasterID INT=0,
@CompanyID TINYINT=0
)
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON 
	DECLARE @ID INT=0;
		IF(@EmailToCandidateID<>0 AND @CaseMasterID <> 0)
			BEGIN
			IF NOT EXISTS (SELECT 1 FROM RangamCaresSuveryEmailTxn  WITH (NOLOCK) WHERE EmailToCandidateID = @EmailToCandidateID AND CaseMasterID=@CaseMasterID)
			BEGIN
			  INSERT INTO [dbo].[RangamCaresSuveryEmailTxn]
				([CaseMasterID]
				,[EmailToCandidateID]
				,[CompanyID])
				VALUES
				(@CaseMasterID
				,@EmailToCandidateID
				,@CompanyID)
				SET @ID=IDENT_CURRENT('RangamCaresSuveryEmailTxn')	
			END
		END
		SELECT @ID
	SET NOCOUNT OFF
  END TRY
 BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END



/****** Object:  StoredProcedure [dbo].[Beta_Usp_RangamCaresWorkingCases]    Script Date: 10/14/2019 2:43:28 AM ******/
SET ANSI_NULLS ON

GO

