
CREATE PROCEDURE [Beta_usp_Insert_Sponsorship_Notification_ToUser] 
/*
Author		: Shailesh Desai
Created On	: 22/JAN/2019
Description	: Selection for employment Sponsorship Notification Details...............
Parameters	: EXEC  [dbo].[Beta_usp_Insert_Sponsorship_Notification_ToUser] 5413740,1081,1								
*/
@EmploymentOATXNID INT = 0
,@SponsorshipID INT=0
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
             WHERE ViewPath = '/Views/MailTemplate/EmploymentSponsorshipEmail.cshtml'
             AND CompanyID = @CompanyID;


		-- Requirement and Candidate Details 
			DECLARE @CandidateFName VARCHAR(150)= NULL;
            DECLARE @CandidateLName VARCHAR(150)= NULL;
            DECLARE @Subject VARCHAR(50)= NULL;             
            DECLARE @RequirementClient VARCHAR(250)= NULL;                       
            DECLARE @EmailTo VARCHAR(1000)= NULL;
			DECLARE @EmailCC VARCHAR(1000)= NULL;

			DECLARE @SponsoreshipStatus VARCHAR(150)=NULL
			DECLARE @StartDate DATETIME=NULL
			DECLARE @EndDate DATETIME=NULL
			Declare @Rate Varchar(10) = NULL
			DECLARE @StatusExpiryDate VARCHAR(150)=NULL
			DECLARE @SponsoreshipType VARCHAR(150)=NULL
			DECLARE @IsApproved VARCHAR(10)=NULL		
						 
			SELECT 
					@StartDate = StartDate
					,@EndDate= EndDate
					,@Rate = Rate					
					,@SponsoreshipStatus = SES.SponsoreshipStatus
					,@StatusExpiryDate = StatusExpiryDate
					,@SponsoreshipType = STM.SponsoreshipType
					,@IsApproved = CASE WHEN ES.IsApproved = 1 THEN 'YES' ELSE 'NO' END
			FROM EmploymentSponsorship ES WITH(NOLOCK)
			Inner Join UserMaster UM WITH(NOLOCK) ON UM.UserID = ES.CreatedBy
			Inner Join SponsorshipEmploymentStatus SES WITH(NOLOCK) ON SES.SponsorshipEmploymentStatusID = ES.SponsorshipEmploymentStatusID
			Inner Join SponsorshipTypeMaster STM WITH(NOLOCK) ON STM.SponsorshipTypeID = ES.SponsorshipTypeID
			WHERE ES.EmploymentSponsorshipID = @SponsorshipID
			AND ES.CompanyID = @CompanyID
			ORDER BY ES.EmploymentSponsorshipID DESC

			SELECT @EmailTo = KeyValue From AppConfig WHERE KeyText = 'RangamCares.Sponsoreship.EmailTo' AND CompanyID = @CompanyID
			SELECT @EmailCC = KeyValue From AppConfig WHERE KeyText = 'RangamCares.Sponsoreship.EmailCC' AND CompanyID = @CompanyID


		SELECT	TOP 1
				@CandidateFName = CM.FirstName,
				@CandidateLName = CM.LastName,				
				@EmailTo = CONCAT(@EmailTo,UM.UserEmail,';',BDMUM.UserEmail)
			FROM EmploymentOfferAcceptedTXN eTXN WITH(NOLOCK)
			LEFT JOIN EmploymentVerification CTR WITH(NOLOCK)
				ON  CTR.EmploymentOATXNID=eTXN.EmploymentOATXNID			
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
			
			WHERE eTXN.EmploymentOATXNID=@EmploymentOATXNID
					AND eTXN.CompanyID = @CompanyID
			ORDER BY CTR.EmploymentOATXNID DESC

			IF(@EmailBody IS NOT NULL)
			BEGIN				
				DECLARE @EmailText VARCHAR(MAX)
				SET @EmailText=@EmailBody

				SET @Subject = 'Employment Sponsorship Email';

				SET @EmailText=REPLACE(@EmailText,'#CandidateFirstName#',ISNULL(@CandidateFName,''))
				SET @EmailText=REPLACE(@EmailText,'#CandidateLastName#',ISNULL(@CandidateLName,''))				
				
				SET @EmailText=REPLACE(@EmailText,'#StartDate#',ISNULL(CONVERT(VARCHAR(12),@StartDate,101) ,'--'))
				SET @EmailText=REPLACE(@EmailText,'#EndDate#',ISNULL(CONVERT(VARCHAR(12),@EndDate,101) ,'--'))								

				SET @EmailText=REPLACE(@EmailText,'#Rate#',ISNULL(@Rate,0))
				SET @EmailText=REPLACE(@EmailText,'#SponsoreshipStatus#',ISNULL(@SponsoreshipStatus,'--'))
				SET @EmailText=REPLACE(@EmailText,'#StatusExpiryDate#',ISNULL(@StatusExpiryDate,'--'))
				SET @EmailText=REPLACE(@EmailText,'#SponsoreshipType#',ISNULL(@SponsoreshipType,'--'))
				SET @EmailText=REPLACE(@EmailText,'#IsApproved#',ISNULL(@IsApproved,'--'))

				SET @EmailText=REPLACE(@EmailText,'#ExtNo#','Ext:'+ ISNULL(@Ext,''))
				SET @EmailText=REPLACE(@EmailText,'#UserEmail#',ISNULL(@CurrentUserEmail,''))
				SET @EmailText=REPLACE(@EmailText,'#UserName#',ISNULL(@CurrentUserName,''))

				DECLARE @EID INT=0
				EXEC Beta_usp_IU_EmailNotificationToUser  
					@EmailTo,
					@EmailCC,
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

