

CREATE PROCEDURE [Beta_usp_Insert_RCCaseStatus_Notification_ToUser] 
/*
Author		: SHAILESH DESAI
Created On	: 11/FEB/2019
Description	: Selection for EMPLOYMENT RCCaseStatus Notification Details...............
Parameters	: EXEC  [dbo].[Beta_usp_Insert_RCCaseStatus_Notification_ToUser] 3065,1,1081,1								
*/
@EmploymentOATXNID INT = 0
,@RCCaseStatusID INT=0
,@UserID INT=0
,@CompanyID TINYINT=0
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON


		DECLARE @EmailBody VARCHAR(max)=NULL

		DECLARE @FromEmailID INT=0
		DECLARE @Ext VARCHAR(5)=NULL
		DECLARE @CurrentUserEmail VARCHAR(255)=NULL
		DECLARE @CurrentUserName VARCHAR(50)=''
		DECLARE @LoginUserEmail VARCHAR(50)=''

		SELECT @Ext=Extension,
			@FromEmailID=FM.FromEmailID,
			@CurrentUserEmail=FM.Email,
			@CurrentUserName=UM.DisplayUserName 
			,@LoginUserEmail=um.UserEmail
		FROM UserMaster UM WITH(NOLOCK)
		INNER JOIN UserCompanyTxn uct WITH (NOLOCK) ON uct.UserID = um.UserID
                  INNER JOIN FromEmailMaster FM WITH (NOLOCK) ON uct.FromEmailID = FM.FromEmailID
                                                                 AND FM.IsActive = 1
             WHERE UM.UserID = @UserID
                   AND uct.ClientAccountTypeID = 1
                   AND UCT.CompanyID = @CompanyID;

		SELECT @EmailBody = ViewContent
             FROM ViewMaster WITH (NOLOCK)
             WHERE ViewPath = '/Views/MailTemplate/RangamCaresCaseStatusEmail.cshtml'
             AND CompanyID = @CompanyID;


		-- Requirement and Candidate Details 
			DECLARE @CandidateFName VARCHAR(150)= NULL;
            DECLARE @CandidateLName VARCHAR(150)= NULL;
            DECLARE @Subject VARCHAR(50)= NULL;             
            DECLARE @RequirementClient VARCHAR(250)= NULL;                       
			DECLARE @RequirementCode VARCHAR(250)= NULL;
            DECLARE @EmailTo VARCHAR(1000)= NULL;

			DECLARE @Comment VARCHAR(500)=NULL


			SELECT @Comment = RCD.Comments,
					@EmailTo = UMM.UserEmail
			FROM RCCaseMaster RCM WITH(NOLOCK) 
			INNER JOIN RCCaseDetail RCD WITH(NOLOCK) ON RCM.CaseMasterID = RCD.CaseMasterID
			INNER JOIN UserMaster UMM WITH(NOLOCK) ON UMM.UserID = RCM.RCTeamMemberID
			WHERE RCM.CaseMasterID = @RCCaseStatusID AND RCM.CompanyID=@CompanyID
			 

		SELECT	TOP 1
				@CandidateFName = CM.FirstName,
				@CandidateLName = CM.LastName,
				@RequirementClient = client.ClientName,
				@RequirementCode = RM.RequirementCode				
			FROM EmploymentOfferAcceptedTXN eTXN WITH(NOLOCK)
			LEFT JOIN RCCaseMaster RCM WITH(NOLOCK)
				ON  RCM.EmploymentOATXNID=eTXN.EmploymentOATXNID
			INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)
				ON OAT.OfferAcceptedTXNID=eTXN.OfferAcceptedTXNID
			INNER JOIN MultipleSelection MS WITH(NOLOCK)
				ON MS.MultipleSelectionID=OAT.MultipleSelectionID			
			INNER JOIN Selection S WITH(NOLOCK)
				ON  MS.SelectionID=s.SelectionID
			INNER JOIN vw_CandidateBasicDetail CM WITH(NOLOCK)
				ON  CM.CandidateID=S.CandidateID
			INNER JOIN RequirementMaster RM WITH(NOLOCK)
				ON  RM.RequirementID=S.RequirementID
			left JOIN RequirementUserTxn RUT WITH(NOLOCK)
				ON RUT.RequirementID = RM.RequirementID
			left JOIN UserMaster UM WITH(NOLOCK)
				ON UM.UserID = RUT.AccountManager
			LEFT JOIN RequirementBusinessDevelopmentManagerUserTxn RBDM WITH(NOLOCK)
				ON RBDM.RequirementID = RM.RequirementID
			LEFT JOIN UserMaster BDMUM WITH(NOLOCK)
				ON BDMUM.UserID = RBDM.BDMUserID
			INNER JOIN ClientMaster client WITH(NOLOCK)
				ON client.ClientID=RM.ClientID
			
			WHERE eTXN.EmploymentOATXNID=@EmploymentOATXNID
			ORDER BY RCM.EmploymentOATXNID DESC

			IF(@EmailBody IS NOT NULL)
			BEGIN				
				DECLARE @EmailText VARCHAR(MAX)
				SET @EmailText=@EmailBody

				SET @Subject = 'Rangam Cares Case Status Notification';

				SET @EmailText=REPLACE(@EmailText,'#CandidateFirstName#',ISNULL(@CandidateFName,''))
				SET @EmailText=REPLACE(@EmailText,'#CandidateLastName#',ISNULL(@CandidateLName,''))
				SET @EmailText=REPLACE(@EmailText,'#ClientName#',ISNULL(@RequirementClient,''))
				SET @EmailText=REPLACE(@EmailText,'#ReqCode#',ISNULL(@RequirementCode,''))
				SET @EmailText=REPLACE(@EmailText,'#Comments#',ISNULL(@Comment,''))				

				SET @EmailText=REPLACE(@EmailText,'#ExtNo#','Ext:'+ ISNULL(@Ext,''))
				SET @EmailText=REPLACE(@EmailText,'#UserEmail#',ISNULL(@CurrentUserEmail,''))
				SET @EmailText=REPLACE(@EmailText,'#UserName#',ISNULL(@CurrentUserName,''))

				DECLARE @EID INT=0
				EXEC Beta_usp_IU_EmailNotificationToUser  
					@EmailTo,
					NULL,
					@CurrentUserEmail,
					@Subject,
					@EmailText,
					@FromEmailID,
					@UserID,
					@CompanyID,
					@EID OUTPUT
			END

			
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

