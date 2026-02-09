
CREATE PROCEDURE [Beta_usp_Get_EmployeeDelayedDetails]
-- =============================================
-- Author:	 SHAILESH DESAI
-- Create date: 04 JAN 2019
-- Description: Get Rangam Cares Delayed email details for VMS Email
-- =============================================

/* EXEC  [dbo].[Beta_usp_Get_EmployeeDelayedDetails] 
	1341,109952,1
*/

@UserID              INT     = 0,
@SelectionID         INT     = 0,
@CompanyID           TINYINT = 0

AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

			 Declare @RoleID INT = 0
			 ,@FromEmailID INT = 0,
			 @FromEmail varchar(50) = NULL;
			 SELECT @RoleID = RoleID From UserMaster
			 WHERE UserID = @UserID

			 IF(@RoleID = 23)
			 BEGIN
				SELECT @FromEmailID = FromEmailID From FromEmailMaster
				WHERE UserID = @UserID
			 END
			 ELSE
			 BEGIN
				SELECT @FromEmailID = FromEmailID From FromEmailMaster
				WHERE Email = 'rangamcares@rangam.com' AND UserID is NULL
			 END
			 
             --Email body
             DECLARE @EmailBody VARCHAR(MAX)= NULL;
             
			 SELECT @EmailBody = ViewContent
             FROM ViewMaster WITH (NOLOCK)
             WHERE ViewPath = '/Views/MailTemplate/RangamCaresDelayed.cshtml'
             AND CompanyID = @CompanyID;
             

             -- Requirement and Candidate Details 
             DECLARE @CandidateName VARCHAR(150)= NULL;
             DECLARE @RequirementCode VARCHAR(50)= NULL;
             DECLARE @RequirementJobTitle VARCHAR(150)= NULL;
             DECLARE @RequirementAddress VARCHAR(150)= NULL;
             DECLARE @RequirementClient VARCHAR(250)= NULL;
             DECLARE @RequirementID INT= 0;
             DECLARE @CandidateID INT= 0;
             DECLARE @CandidateFName VARCHAR(100)= NULL;
             DECLARE @EmailTo VARCHAR(1000)= NULL;
			 DECLARE @EmailCc VARCHAR(1000)= NULL;
			 DECLARE @EmailBcc VARCHAR(1000)= NULL;
			 DECLARE @EmploymentOATXNID INT= 0;
			 DECLARE @VMSName VARCHAR(100)= NULL;
			 
			 SELECT @EmailBcc = KeyValue From AppConfig WHERE KeyText = 'RangamCares.Delayed.EmailBCC' AND CompanyID = @CompanyID

             SELECT @EmploymentOATXNID = eTXN.EmploymentOATXNID,
					@CandidateID = s.CandidateID,
                    @RequirementID = RM.RequirementID,
                    @CandidateName = nullif(CONCAT (CM.FirstName,' ',NULLIF(CONCAT (CM.LastName,' '), ' ')), ''),
                    @CandidateFName = FirstName,
                    @RequirementCode = ISNULL(rm.RequirementCode, '--'),                   
                    @EmailTo = CCT.Email,
					@EmailCc = CONCAT(UM.UserEmail,';',UMTL.UserEmail),
					@EmailBcc = @EmailBcc,
					@VMSName = 
					LEFT(ClientContactName, CASE WHEN charindex(' ', ClientContactName) = 0 THEN 
					   LEN(ClientContactName) ELSE charindex(' ', ClientContactName) - 1 END)
             FROM Selection S
				  INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
				  INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				  INNER JOIN EmploymentOfferAcceptedTXN eTXN WITH(NOLOCK) ON eTXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
                  LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID
				  LEFT JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID AND IsEmailSubscribe = 1 AND CCT.IsActive = 1
				  LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
				  LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RUT.AccountManager
				  LEFT JOIN RequirementUserTxn RUTL WITH (NOLOCK) ON RUTL.RequirementID = RM.RequirementID
				  LEFT JOIN UserMaster UMTL WITH (NOLOCK) ON UMTL.UserID = RUTL.TeamLead
             WHERE s.SelectionID = @SelectionID
                   AND S.CompanyID = @CompanyID;


             --Replace above values in Email Body
             DECLARE @EmailSubject VARCHAR(1000)= NULL;

			 SET @EmailSubject = 'Delayed Notification Email';
			 
			 SET @EmailBody=REPLACE(@EmailBody,'#VMSName#',ISNULL(@VMSName,''))
			 SET @EmailBody=REPLACE(@EmailBody,'#CandidateName#',ISNULL(@CandidateName,''))				 
             

             SELECT @EmploymentOATXNID AS EmploymentOATXNID,
					@RequirementID AS RequirementID,
                    @CandidateID AS CandidateID,
                    @EmailTo AS EmailTo,
					@EmailCc AS EmailCc,
					@EmailBcc AS EmailBcc,
                    @EmailBody AS EmailBody,
                    @EmailSubject AS EmailSubject,
					@FromEmailID as FromEmailID,
					'rangamcares@rangam.com' AS FromEmail;


			SELECT UM.DisplayUserName,EmailTo,EmailCC AS EmailCc,EmailBcc,ED.EmailSubject,ED.EmailBody,ED.CreatedDate
			FROM EmployeeDelayed ED WITH(NOLOCK)
			Inner Join UserMaster UM WITH(NOLOCK) ON UM.UserID = ED.CreatedBy
			WHERE ED.EmploymentOATXNID=@EmploymentOATXNID
			AND ED.CompanyID=@CompanyID
			ORDER BY ED.EmployeeDelayedID DESC

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

