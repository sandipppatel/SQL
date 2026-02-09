CREATE PROCEDURE [Usp_GetAll_CandidateWiseSMSDetails]
/*
Author		: Shailesh Desai
Created On	: 04/01/2018
Description	: SMS  Usp_GetAll_SMSMaster Candidate wise...............
Parameters	: EXEC  [dbo].[Usp_GetAll_CandidateWiseSMSDetails]
				@CandidateID INT = 1
				
*/
	 @CandidateID INT = 1
	
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
				

		SELECT SMS.SMSID			
			,sms.SMSBody
			,FORMAT(sms.SMSDateTime , 'MM/dd/yyyy HH:mm:ss') AS SMSDate
			,sms.CandidateID
			,ISNULL(NULLIF(CONCAT(cm.FirstName,' ',NULLIF(CONCAT(cm.LastName,' '),' ')),''),cm.Email)AS CandidateName
			,SMSStatus = CASE WHEN IsSMSReceiveOrSend = 1 THEN 'Send' ELSE  'Receive' END
			,SMSSent = CASE WHEN SMSActualStatus = 1 THEN 'Success' WHEN SMSActualStatus = 0 THEN  'Failed' ELSE '--' END
			,Um.DisplayUserName+' X '+isnull(um.Extension,00) AS SMSLogby
			,um.UserID as SMSLogByID
			,rm.RequirementID
			,rm.RequirementCode
		 	,COUNT(1) over() as TotalCount			
		FROM SMSMaster SMS WITH(NOLOCK)			 
			INNER JOIN CandidateMaster cm WITH(NOLOCK)
				ON cm.CandidateID=SMS.CandidateID			
			INNER JOIN UserMaster um WITH(NOLOCK)
				ON um.UserID=SMS.UserID
			LEFT JOIN RequirementMaster rm with(nolock)
				on rm.RequirementID=SMS.RequirementID

		WHERE SMS.CandidateID = @CandidateID
		
		ORDER BY SMSID Desc
		
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

