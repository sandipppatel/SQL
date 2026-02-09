

CREATE PROCEDURE [Beta_usp_Insert_Counselling_Notification_ToUser] 
/*
Author		: Shailesh Desai
Created On	: 17/01/2019
Description	: Selection for employment Counselling Notification Details...............
Parameters	: EXEC  [dbo].[Beta_usp_Insert_Counselling_Notification_ToUser] 5413740,1081,1								
*/
@EmploymentOATXNID INT = 0
,@CounsellingID INT=0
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
		INNER JOIN UserCompanyTxn uct WITH(NOLOCK)
			ON uct.UserID=um.UserID 
		INNER JOIN FromEmailMaster FM WITH(NOLOCK)
			ON uct.FromEmailID=FM.FromEmailID AND FM.IsActive=1					
		WHERE UM.UserID=@UserID 
			AND uct.ClientAccountTypeID=1
		 AND UM.CompanyID=@CompanyID

		SELECT @EmailBody = ViewContent
             FROM ViewMaster WITH (NOLOCK)
             WHERE ViewPath = '/Views/MailTemplate/EmploymentCounselingEmail.cshtml'
             AND CompanyID = @CompanyID;


		-- Requirement and Candidate Details 
			DECLARE @CandidateFName VARCHAR(150)= NULL;
            DECLARE @CandidateLName VARCHAR(150)= NULL;
            DECLARE @Subject VARCHAR(50)= NULL;             
            DECLARE @RequirementClient VARCHAR(250)= NULL;                       
            DECLARE @EmailTo VARCHAR(1000)= NULL;
			DECLARE @EmailCC VARCHAR(1000)= NULL;

			DECLARE @PurposeText VARCHAR(500)=NULL
			DECLARE @StartDate DATETIME=NULL
			DECLARE @EndDate DATETIME=NULL
			Declare @Rate Varchar(10) = NULL
			Declare @Complete Varchar(10) = NULL
			Declare @HRComm Varchar(500) = NULL

			 SELECT @PurposeText=EF.Purpose
				,@StartDate=ef.StartDate
				,@EndDate=ef.EndDate
				,@Rate = EF.Rate
				,@HRComm = EF.HRComments
				,@Complete = CASE WHEN EF.IsComplete = 1 THEN 'YES' ELSE 'NO' END
			  FROM EmploymentCounselling EF WITH(NOLOCK)			  
				WHERE EF.CounsellingID = @CounsellingID AND EF.CompanyID=@CompanyID

				SELECT @EmailTo = KeyValue From AppConfig WHERE KeyText = 'RangamCares.Counselling.EmailTo' AND CompanyID = @CompanyID
				SELECT @EmailCC = KeyValue From AppConfig WHERE KeyText = 'RangamCares.Counselling.EmailCC' AND CompanyID = @CompanyID

		SELECT	TOP 1
				@CandidateFName = CM.FirstName,
				@CandidateLName = CM.LastName,				
				@EmailTo = @EmailTo --CONCAT('timesheets@rangam.com;',UM.UserEmail,';',BDMUM.UserEmail)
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
			WHERE eTXN.EmploymentOATXNID=@EmploymentOATXNID
				AND eTXN.CompanyID = @CompanyID
			ORDER BY CTR.EmploymentOATXNID DESC

			IF(@EmailBody IS NOT NULL)
			BEGIN				
				DECLARE @EmailText VARCHAR(MAX)
				SET @EmailText=@EmailBody

				SET @Subject = 'Employment Counseling Email';

				SET @EmailText=REPLACE(@EmailText,'#CandidateFirstName#',ISNULL(@CandidateFName,''))
				SET @EmailText=REPLACE(@EmailText,'#CandidateLastName#',ISNULL(@CandidateLName,''))
				
				SET @EmailText=REPLACE(@EmailText,'#Rate#',ISNULL(@Rate,'0'))
				SET @EmailText=REPLACE(@EmailText,'#StartDate#',ISNULL(CONVERT(VARCHAR(12),@StartDate,101) ,'--'))
				SET @EmailText=REPLACE(@EmailText,'#EndDate#',ISNULL(CONVERT(VARCHAR(12),@EndDate,101) ,'--'))
				SET @EmailText=REPLACE(@EmailText,'#Purpose#',ISNULL(@PurposeText,''))
				SET @EmailText=REPLACE(@EmailText,'#Complete#',ISNULL(@Complete,''))
				SET @EmailText=REPLACE(@EmailText,'#HRComments#',ISNULL(@HRComm,'--'))
				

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

