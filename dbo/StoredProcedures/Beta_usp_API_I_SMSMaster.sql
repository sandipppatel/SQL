CREATE PROCEDURE [Beta_usp_API_I_SMSMaster] 
/*
	Author:	Kruti Tur
	Created date:	05-Mar-2024
	Description:	Manipulation of SMSMaster Table.	
	---Select LEN('Download Rangam Talent Network to find & apply for jobs near you and track the status of your application: https://www.rangam.com/Home/DownloadApp')
	-- EXEC Beta_usp_API_I_SMSMaster 0,1,'','','9998012345',23,2,1,1,1

*/
@SMSID INT = 0
,@SMSStatus INT = 0
,@SentDateTime DATETIME = NULL
,@SMSBody VARCHAR(350) = ''
,@SMSNumber VARCHAR(15) = ''
,@CandidateID INT = 0
,@RequirementID INT = 0
,@UserID INT = 0
,@ActionID INT = 0
,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY		
		SET NOCOUNT ON
			Declare @CountryCode INT = 1, @IsMarketingSMSDone  bit = 0;
			DECLARE @Number Varchar(15)
			SET @Number = CASE WHEN LEN(@SMSNumber) = 11 THEN SUBSTRING(@SMSNumber,2,11) ELSE @SMSNumber END

			SET @Number = Replace(@SMSNumber,'-',''); 
			
			DoMarketingSMS:
		IF(LEN(@Number)=10) 
		BEGIN  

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
				,1
				,@CandidateID
				,@RequirementID
				,@UserID
				,@ActionID
				,@CompanyID
			) 
			
			IF @IsMarketingSMSDone = 0 and (PATINDEX('%taking time off%',@SMSBody) = 0 OR PATINDEX('%is delayed%',@SMSBody) = 0)
			 BEGIN
				   IF NOT EXISTS(Select 1 from CandidateFlag WITH(NOLOCK) Where CandidateID = @CandidateID and FlagID in (2,11))
				    AND NOT EXISTS(Select 1 from CandidateTokenTxn WITH(NOLOCK) Where CandidateID = @CandidateID)
				    AND NOT EXISTS(Select 1 from [SMSMaster] WITH(NOLOCK) Where CandidateID = @CandidateID and SMSDateTime >= DATEADD(day,-31,getdate()) and PATINDEX('Download Rangam Talent Network to find%', SMSBody) >= 1)
				   BEGIN
					   Set @IsMarketingSMSDone = 1;
					   Set @SMSBody = 'Download Rangam Talent Network to find & apply for jobs near you and track the status of your application: https://www.rangam.com/Home/DownloadApp'
					   GOTO DoMarketingSMS;
				   END 
			END
		END
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

