
-- =============================================
-- Author:	 SHAILESH DESAI
-- Create date: 04 JAN 2019
-- Description: Get Rangam Cares Delayed email details for VMS Email
-- =============================================
CREATE PROCEDURE [Beta_usp_RangamCares_EmailDetail]

/* EXEC  [dbo].[Beta_usp_RangamCares_EmailDetail] 
	109952,1,1
*/

@UserID              INT     = 0,
@SelectionID         INT     = 0,
@Type				 INT	 = 0,  -- 1 = Delayed,0 = TimeOff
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
				WHERE Email = 'rangamcares@rangam.com'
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

             SELECT @CandidateID = s.CandidateID,
                    @RequirementID = RM.RequirementID,
                    @CandidateName = NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''),
                    @CandidateFName = FirstName,
                    @RequirementCode = ISNULL(rm.RequirementCode, '--'),                   
                    @EmailTo = CONCAT(CCT.Email, ';', UM.UserEmail)
             FROM Selection S
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
                  LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID
				  LEFT JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID
				  LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
				  LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RUT.AccountManager
             WHERE s.SelectionID = @SelectionID
                   AND S.CompanyID = @CompanyID;


             --Replace above values in Email Body
             DECLARE @EmailSubject VARCHAR(1000)= NULL;

			 IF(@Type = 1)
				 BEGIN
					SET @EmailSubject = 'Delayed Email';
				 END
			 ELSE
				BEGIN
					SET @EmailSubject = 'Time Off Email';
				END
             

             SELECT @RequirementID AS RequirementID,
                    @CandidateID AS CandidateID,
                    @EmailTo AS EmailTo,
                    @EmailBody AS EmailBody,
                    @EmailSubject AS EmailSubject,
					@FromEmailID as FromEmailID,
					'rangamcares@rangam.com' AS FromEmail;

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

