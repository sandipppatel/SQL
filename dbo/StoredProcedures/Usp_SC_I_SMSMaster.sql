

CREATE PROCEDURE[Usp_SC_I_SMSMaster]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 09-05-2024
-- Description:	Insert SMS Master Data
-- =============================================
 @SMSStatus INT = 0
,@SMSBody VARCHAR(250) = ''
,@SMSNumber VARCHAR(15) = ''
,@CandidateID INT = 0
,@RequirementID INT = 0
,@UserID INT = 0
,@ActionID INT = 0
,@CompanyID INT=0
,@IsSMSReceiveOrSend AS BIT = 0
AS
BEGIN
	BEGIN TRY		
		SET NOCOUNT ON
			Declare @CountryCode INT = 1, @IsMarketingSMSDone  bit = 0;
			
			DoMarketingSMS:

			INSERT INTO [SMSMaster] (
				SMSBody
				,SMSNumber
				,SMSDateTime
				,SMSStatus
				,IsSMSReceiveOrSend
				,CandidateID
				,RequirementID
				,UserID
				,ActionID
				,CompanyID
				)
			VALUES (
				@SMSBody
				,CONCAT(@CountryCode,Replace(@SMSNumber,'-',''))
				,GETDATE()
				,@SMSStatus
				,@IsSMSReceiveOrSend
				,@CandidateID
				,@RequirementID
				,@UserID
				,@ActionID
				,@CompanyID
			);
			
			SELECT 1;
			 
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

