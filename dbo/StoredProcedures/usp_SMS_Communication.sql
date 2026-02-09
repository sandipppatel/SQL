

---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [usp_SMS_Communication] 
/*
	Author		:	Shailesh Desai 
	Created date:	07-12-2017
	Description	:	Requirement OR Candidate SMS
					
 	Parameters	:	EXEC	 [dbo].[usp_SMS_Communication] 
						@Flag =null, 
						@PageNo  = 1,  
						@PageSize  = 20,
						@RequirementID = NULL,
						@ID int = NULL
*/
(
	@Flag int=null, 
	@PageNo INT = 1,  
	@PageSize INT = 20,
	@ID int= NULL,
	@RdFrom   INT = 0)
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	DECLARE @FirstRec INT  
	SELECT @FirstRec = (@PageNo - 1) * @PageSize  


	IF (@RdFrom = 0)
		BEGIN
			If(@Flag=1)
				BEGIN
		-- for requirement SMS
		SELECT SMS.SMSID			
			,sms.SMSBody
			,FORMAT(sms.SMSDateTime , 'MM/dd/yyyy HH:mm:ss') AS SMSDate
			,sms.CandidateID
			,ISNULL(NULLIF(CONCAT(cm.FirstName,' ',NULLIF(CONCAT(cm.LastName,' '),' ')),''),cm.Email)AS CandidateName
			,SMSStatus = CASE WHEN IsSMSReceiveOrSend = 1 THEN 'Send' ELSE  'Receive' END
			,SMSSent = CASE WHEN SMSActualStatus = 1 THEN 'Success' WHEN SMSActualStatus = 0 THEN  'Failed' ELSE '--' END
			,Um.DisplayUserName+' X '+isnull(um.Extension,00) AS SMSLogby
			,um.UserID as SMSLogByID
		 	,COUNT(1) over() as TotalCount			
		FROM SMSMaster SMS WITH(NOLOCK)			 
			INNER JOIN CandidateMaster cm WITH(NOLOCK)
				ON cm.CandidateID=SMS.CandidateID			
			INNER JOIN UserMaster um WITH(NOLOCK)
				ON um.UserID=SMS.UserID
		WHERE SMS.RequirementID=@ID
		AND UM.RoleID <> 23
			Order by SMS.SMSID desc  
			OFFSET @FirstRec Rows  
		FETCH NEXT @PageSize ROWS ONLY;  
    END
			ELSE IF(@Flag=2)
				BEGIN
			-- for Candidate SMS
			SELECT SMS.SMSID			
			,sms.SMSBody
			,FORMAT(sms.SMSDateTime , 'MM/dd/yyyy HH:mm:ss') AS SMSDate
			,rm.RequirementID
			,ISNULL(rm.RequirementCode,'--') AS RequirementCode
			,SMSStatus = CASE WHEN IsSMSReceiveOrSend = 1 THEN 'Send' ELSE  'Receive' END
			,SMSSent = CASE WHEN SMSActualStatus = 1 THEN 'Success' WHEN SMSActualStatus = 0 THEN  'Failed' ELSE '--' END
			,Um.DisplayUserName+' X '+isnull(um.Extension,00) AS SMSLogby
			,um.UserID as SMSLogByID
		 	,COUNT(1) over() as TotalCount			
		FROM SMSMaster SMS WITH(NOLOCK)
		Left JOIN RequirementMaster rm WITH(NOLOCK)
				ON rm.RequirementID=SMS.RequirementID
			INNER JOIN UserMaster um WITH(NOLOCK)
				ON um.UserID=SMS.UserID
		WHERE SMS.CandidateID=@ID
		AND UM.RoleID <> 23
			Order by SMS.SMSID desc  
			OFFSET @FirstRec Rows  
		FETCH NEXT @PageSize ROWS ONLY;  
		END
		END
	ELSE
		BEGIN
			SELECT SMS.SMSID			
			,sms.SMSBody
			,FORMAT(sms.SMSDateTime , 'MM/dd/yyyy HH:mm:ss') AS SMSDate
			,rm.RequirementID
			,ISNULL(rm.RequirementCode,'--') AS RequirementCode
			,SMSStatus = CASE WHEN IsSMSReceiveOrSend = 1 THEN 'Send' ELSE  'Receive' END
			,SMSSent = CASE WHEN SMSActualStatus = 1 THEN 'Success' WHEN SMSActualStatus = 0 THEN  'Failed' ELSE '--' END
			,Um.DisplayUserName+' X '+isnull(um.Extension,00) AS SMSLogby
			,um.UserID as SMSLogByID
		 	,COUNT(1) over() as TotalCount			
		FROM SMSMaster SMS WITH(NOLOCK)
		Left JOIN RequirementMaster rm WITH(NOLOCK)
				ON rm.RequirementID=SMS.RequirementID
			INNER JOIN UserMaster um WITH(NOLOCK)
				ON um.UserID=SMS.UserID
		WHERE SMS.CandidateID=@ID
		AND UM.RoleID = 23
			Order by SMS.SMSID desc  
			OFFSET @FirstRec Rows  
		FETCH NEXT @PageSize ROWS ONLY; 
		END
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

