
CREATE PROCEDURE [Beta_usp_Insert_Shift_Notification_ToUser] 
/*
Author		: Shailesh Desai
Created On	: 22/JAN/2019
Description	: Selection for employment Sponsorship Notification Details...............
Parameters	: EXEC  [dbo].[Beta_usp_Insert_Shift_Notification_ToUser] 5413740,1081,1								
*/
@EmploymentOATXNID INT = 0
,@ShiftID INT=0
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
             WHERE ViewPath = '/Views/MailTemplate/EmploymentShiftChangeEmail.cshtml'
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
			Declare @TillDate  DATETIME=NULL
			DECLARE @ShiftTime VARCHAR(150)=NULL
			DECLARE @NewShiftTime VARCHAR(150)=NULL
			DECLARE @IsTemporary VARCHAR(10)=NULL		
			

			SELECT 
					@StartDate = StartDate
					,@EndDate= EndDate									
					,@IsTemporary = CASE WHEN ESC.IsTemporary = 1 THEN 'YES' ELSE 'NO' END
					,@ShiftTime = CurrentShiftTimeStart + ' - ' + CurrentShiftTimeEnd					
					,@NewShiftTime = NewShiftTimeStart + ' - ' + NewShiftTimeEnd
					,@TillDate = TillDate
			FROM EmploymentShiftChange ESC WITH(NOLOCK)			
			WHERE ESC.EmploymentShiftChangeID = @ShiftID
			AND ESC.CompanyID = @CompanyID
			ORDER BY ESC.EmploymentShiftChangeID DESC

			SELECT @EmailTo = KeyValue From AppConfig WHERE KeyText = 'RangamCares.ShiftChange.EmailTo' AND CompanyID = @CompanyID
			SELECT @EmailCC = KeyValue From AppConfig WHERE KeyText = 'RangamCares.ShiftChange.EmailCC' AND CompanyID = @CompanyID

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

				SET @Subject = 'Employment Shift Change Email';

				SET @EmailText=REPLACE(@EmailText,'#CandidateFirstName#',ISNULL(@CandidateFName,''))
				SET @EmailText=REPLACE(@EmailText,'#CandidateLastName#',ISNULL(@CandidateLName,''))				
				
				SET @EmailText=REPLACE(@EmailText,'#StartDate#',ISNULL(CONVERT(VARCHAR(12),@StartDate,101) ,'--'))
				SET @EmailText=REPLACE(@EmailText,'#EndDate#',ISNULL(CONVERT(VARCHAR(12),@EndDate,101) ,'--'))								

				
				SET @EmailText=REPLACE(@EmailText,'#CurrentShiftTime#',ISNULL(@ShiftTime,'--'))
				SET @EmailText=REPLACE(@EmailText,'#NewShiftTime#',ISNULL(@NewShiftTime,'--'))				
				SET @EmailText=REPLACE(@EmailText,'#IsTemporary#',ISNULL(@IsTemporary,'--'))
				SET @EmailText=REPLACE(@EmailText,'#TillDate#',ISNULL(CONVERT(VARCHAR(12),@TillDate,101) ,'--'))	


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

