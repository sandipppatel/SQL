
CREATE PROCEDURE [Beta_usp_Get_RangamCaresSurveyRequest_Notification_ToCandidate_V2] 
--	Author		: Sweta Rana
--	CreatedOn	: 11-9-2019
--	Description	: Rangam Cares survey Request all details with email template...............				
--	Parameters	: EXEC  [dbo].[Beta_usp_Get_RangamCaresSurveyRequest_Notification_ToCandidate] 1,10950511,2374,1
/*----------------------------------------------------------------------------------------------------
Update History :-
----------------------------------------------------------------------------------------------------
SrNo.			UpdatedDate						UpdatedBy                   Description
1.				16 Jan 2024						Ravisha						Change survey link
----------------------------------------------------------------------------------------------------*/
@CompanyID TINYINT = 0
,@CandidateID INT = 0
,@UserID INT=0
,@ClientAccountTypeID INT =0
,@CaseMasterID INT=0

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

--==============USER INFORMATION ===========================
		DECLARE @FromEmailID INT=0
		DECLARE @Ext VARCHAR(5)=NULL
		DECLARE @CurrentUserEmail VARCHAR(255)=NULL
		DECLARE @CurrentUserName VARCHAR(50)=''
		DECLARE @LoginUserEmail VARCHAR(50)=''
		DECLARE @UserCellNo VARCHAR(20)=NULL
		DECLARE @EmailBody VARCHAR(max)=NULL
		DECLARE @EmailSubject VARCHAR(200)=NULL
		DECLARE @UserWorkPhone VARCHAR(20)=NULL

		--SELECT @Ext=Extension,
		--	@FromEmailID=FM.FromEmailID,
		--	@CurrentUserEmail=FM.Email,
		--	@CurrentUserName=UM.DisplayUserName 
		--	,@LoginUserEmail=um.UserEmail
		--	,@UserCellNo=um.CellPhone
		--FROM UserMaster UM WITH(NOLOCK)
		--INNER JOIN UserCompanyTxn uct WITH(NOLOCK)
		--	ON uct.UserID=um.UserID 
		--INNER JOIN FromEmailMaster FM WITH(NOLOCK)
		--	ON uct.FromEmailID=FM.FromEmailID AND FM.IsActive=1				
		-- WHERE UM.UserID=@UserID 
		--	AND uct.ClientAccountTypeID=@ClientAccountTypeID 
		--	AND uct.CompanyID=@CompanyID

		IF OBJECT_ID('tempdb..#UserTemp') IS NOT NULL
                 BEGIN
                     DROP TABLE #UserTemp;
                 END;

		CREATE TABLE #UserTemp
		(
			
			Extension VARCHAR(5),
			FromEmailID INT,
			CurrentUserEmail VARCHAR(255),
			CurrentUserName VARCHAR(50),
			LoginUserEmail VARCHAR(50),
			UserCellNo VARCHAR(20),
			UserWorkPhone VARCHAR(20),
		)

		

		INSERT INTO #UserTemp EXEC Beta_usp_Get_UserSignatureByUserID @UserID, @CompanyID, @ClientAccountTypeID 

		SELECT 
			@Ext=Extension
			,@FromEmailID=FromEmailID
			,@CurrentUserEmail=CurrentUserEmail
			,@CurrentUserName=CurrentUserName 
			,@LoginUserEmail=LoginUserEmail
			,@UserCellNo=UserCellNo
			,@UserWorkPhone=UserWorkPhone
			FROM #UserTemp


	--==============END OF USER INFO ===========================
		DECLARE @CandidateName VARCHAR(150)=NULL
		DECLARE @CandidateEmail VARCHAR(255)=NULL
		DECLARE @RequirementID int=0
		--DECLARE @CandidateID INT=0		
		DECLARE @url VARCHAR(1000)=NULL
		DECLARE @Template VARCHAR(MAX)=NULL

		
	SELECT @url=KeyValue
					FROM AppConfig with(nolock)
					 WHERE CompanyID = @CompanyID
							  AND KeyText = 'SiteURL.CRA';
	DECLARE @ActionName VARCHAR(50)='Acknowledge/RangamCaresSurvey?sp=';
	DECLARE @SurveyMasterID INT, @SurveyMemberTypeID INT
	SELECT @SurveyMasterID = KeyValue from AppConfig with(nolock) where KeyText = 'Survey.RangamCaresSurvey' AND CompanyID = 1				
	SELECT @SurveyMemberTypeID = SurveyMemberTypeID  FROM SurveyMemberType  with(nolock) WHERE SurveyMemberTypeName = 'Candidate'

		DECLARE @qs VARCHAR(500)=NULL,@encoded VARCHAR(500)=NULL
		SET @qs='id='+ LTRIM(RTRIM(STR(@CandidateID)))
		SET @qs=@qs+'&cid='+LTRIM(RTRIM(STR(@CaseMasterID)))
		SET @qs=@qs+'&smID='+LTRIM(RTRIM(STR(@SurveyMasterID)))
		SET @qs=@qs+'&mtID='+LTRIM(RTRIM(STR(@SurveyMemberTypeID)))
		SET @qs=@qs+'&sentDate='+ LTRIM(RTRIM(CONVERT(varchar,GETDATE(),101)))
		--SELECT @encoded=dbo.UrlEncode([dbo].[Encrypt](@qs,'rangam','sarkar', 'SHA1', 2,'OFRna73m*aze01xY',256))
		--SELECT @encoded=[dbo].[AESEncrypt](@qs)
		SELECT @encoded=dbo.UrlEncode([dbo].[AESEncrypt](@qs))
		SET @URL=@url+@ActionName+@encoded


	IF(@CandidateID > 0)
	--================Set Varibale ===========================

	SELECT	@CandidateID=CM.CandidateID
			,@CandidateName=nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),'') 
			,@CandidateEmail=cm.Email		
		FROM CandidateMaster CM WITH (NOLOCK) 			
		WHERE CM.CandidateID=@CandidateID			
		AND CM.CompanyID=@CompanyID

	--EMAIL TEMPLATE
				
			DECLARE @Emailcc VARCHAR(500)=NULL
					
			SELECT @Emailcc=keyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText='RCI.Common.HR'
					AND CompanyID=@CompanyID
			SET @EmailSubject= 'Rangam Cares Survey'


			--Get Email Template
			SELECT @Template=ViewContent
			FROM ViewMaster WITH (NOLOCK) 
			WHERE ViewPath='/Views/MailTemplate/RangamCaresSurvey.cshtml' AND CompanyID=@CompanyID
							
	IF @Template IS NOT NULL
		 BEGIN
		 
         SET @Template=REPLACE(@Template,'#ExtNo#','Ext:'+ ISNULL(@Ext,''))
         SET @Template=REPLACE(@Template,'#UserEmail#',ISNULL(@CurrentUserEmail,''))
         SET @Template=REPLACE(@Template,'#UserName#',ISNULL(@CurrentUserName,''))
         SET @Template=REPLACE(@Template,'#CandidateID#',ISNULL(@CandidateID,''))
         SET @Template=REPLACE(@Template,'#CandidateName#',ISNULL(@CandidateName,''))
         SET @Template = REPLACE(@Template, '#OnBoardSurveyUrl#', ISNULL(@URL,''))
	     --SET @Template=REPLACE(@Template,'#UserWorkPhone#',ISNULL(@UserWorkPhone,''))
		SET @Template=REPLACE(@Template,'#UserDirectPhone#',CASE WHEN @UserWorkPhone IS NOT NULL AND @UserWorkPhone<>'908-704-8843' THEN '<b>Direct Phone :</b>'+@UserWorkPhone ELSE '' END)
					
		 END
			SELECT CandidateID=@CandidateID
					,EmailTo=@CandidateEmail
					,EmailSubject=@EmailSubject
					,EmailBody=@Template
					,EmailSentTypeID= 12 --RangamCares Survey Mail to Candidate
					,EmailForward=@CurrentUserEmail
					,FromEmailID=@FromEmailID

SET NOCOUNT OFF	
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

