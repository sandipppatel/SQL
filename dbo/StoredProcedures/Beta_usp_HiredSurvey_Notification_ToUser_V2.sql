


 CREATE PROCEDURE [Beta_usp_HiredSurvey_Notification_ToUser_V2] 
/*
Author		: SHAILESH DESAI
Created On	: 16/March/2020
Description	: Selection for Hired Survey Notification Details...............
Parameters	: EXEC  [dbo].[Beta_usp_HiredSurvey_Notification_ToUser] 
	
----------------------------------------------------------------------------------------------------
Update History :-
----------------------------------------------------------------------------------------------------
SrNo.			UpdatedDate						UpdatedBy                   Description
1.				15 Jan 2024						Ravisha						Change survey link
----------------------------------------------------------------------------------------------------*/

@SelectionID INT = 0	
,@UserID INT=0
,@ClientAccountTypeID INT=0
,@CompanyID TINYINT=0
,@SurveyMasterID INt		
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON


		DECLARE @EmailBody VARCHAR(max)=NULL
		DECLARE @EmailSubject VARCHAR(200)=NULL		
		
		DECLARE @FromEmailID INT=0
		DECLARE @Ext VARCHAR(5)=NULL
		DECLARE @CurrentUserEmail VARCHAR(255)=NULL
		DECLARE @CurrentUserName VARCHAR(50)=''
		DECLARE @LoginUserEmail VARCHAR(50)=''
		DECLARE @UserCellNo VARCHAR(20)=NULL
		DECLARE @UserWorkPhone VARCHAR(20)=NULL

		DECLARE @SDMEmail VARCHAR(255)=NULL
		DECLARE @TLEmail VARCHAR(255)=NULL
		DECLARE @AMEmail VARCHAR(255)=NULL
		DECLARE @SDMID VARCHAR(255)=NULL
		DECLARE @TLID VARCHAR(255)=NULL
		DECLARE @AMID VARCHAR(255)=NULL

		--SELECT @Ext=Extension,
		--	@FromEmailID=FM.FromEmailID,
		--	@CurrentUserEmail=FM.Email,
		--	@CurrentUserName=UM.DisplayUserName 
		--	,@LoginUserEmail=um.UserEmail
		--FROM UserMaster UM WITH(NOLOCK)
		--INNER JOIN UserCompanyTxn uct WITH(NOLOCK)
		--	ON uct.UserID=um.UserID 
		--INNER JOIN FromEmailMaster FM WITH(NOLOCK)
		--	ON uct.FromEmailID=FM.FromEmailID AND FM.IsActive=1					
		--WHERE UM.UserID=@UserID 
		--	AND uct.ClientAccountTypeID=@ClientAccountTypeID
		--	AND UCT.CompanyID=@CompanyID	
			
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

		
		DECLARE @CandidateID INT=0
		DECLARE @RequirementID INT=0
		DECLARE @RequirementCode VARCHAR(50)=NULL
		DECLARE @url VARCHAR(1000)=NULL

		SELECT @url=KeyValue from AppConfig where KeyText='SiteURL' AND CompanyID=@CompanyID

		SELECT @CandidateID = s.CandidateID
				,@RequirementID = s.RequirementID
				,@RequirementCode=ISNULL(RM.RequirementCode,'--')
				,@AMID = RMUSER.AccountManager
				,@AMEmail = AccountManager.UserEmail
				,@TLID = TeamLead
				,@TLEmail = TeamLead.UserEmail
				,@SDMID = SDMID
				,@SDMEmail = SDM.UserEmail
		FROM Selection S  WITH (NOLOCK)
		INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID=S.CandidateID
		INNER JOIN RequirementMaster  RM WITH (NOLOCK) ON RM.RequirementID=S.RequirementID
		LEFT JOIN RequirementUserTxn RMUSER WITH(NOLOCK) ON RMUSER.RequirementID=RM.RequirementID
		LEFT JOIN UserMaster TeamLead WITH(NOLOCK) ON RMUSER.TeamLead=TeamLead.UserID
		LEFT JOIN UserMaster AccountManager WITH(NOLOCK) ON RMUSER.AccountManager=AccountManager.UserID
		LEFT JOIN UserMaster SDM WITH(NOLOCK) ON RMUSER.SDMID = SDM.UserID
		WHERE s.SelectionID=@SelectionID
		AND S.CompanyID=@CompanyID


		SELECT @EmailBody=ViewContent FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/InternalConsultantHireSurveyForUser.cshtml'
			AND CompanyID=@CompanyID

		DECLARE @SiteUrl VARCHAR(500)=NULL
		DECLARE @ActionName VARCHAR(50)='Survey/question?sp=';
		DECLARE @SurveyMemberTypeID INT
				
		
		SELECT @SiteUrl=KeyValue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=@CompanyID AND KeyText='SiteURL.CRA.Rangam'

		 SET @EmailBody=REPLACE(@EmailBody,'#ExtNo#','Ext:'+ ISNULL(@Ext,''))
         SET @EmailBody=REPLACE(@EmailBody,'#UserEmail#',ISNULL(@CurrentUserEmail,''))
         SET @EmailBody=REPLACE(@EmailBody,'#UserName#',ISNULL(@CurrentUserName,''))         
		 SET @EmailBody=REPLACE(@EmailBody,'#UserDirectPhone#',CASE WHEN @UserWorkPhone IS NOT NULL AND @UserWorkPhone<>'908-704-8843' THEN '<b>Direct Phone :</b>'+@UserWorkPhone ELSE '' END)
			

		--Survey For AccountManager
		DECLARE @ID INT=0

		IF(@AMEmail IS NOT NULL)
		BEGIN	
			IF(@EmailBody IS NOT NULL )
			BEGIN	
				DECLARE @qs VARCHAR(500)=NULL,@encoded VARCHAR(500)=NULL
				IF(@SurveyMasterID IS NULL)
				BEGIN
					SELECT @SurveyMasterID = KeyValue  FROM AppConfig WHERE KeyText = 'Survey.OfferAccepted' AND CompanyID = 1					
				END
				SELECT @SurveyMemberTypeID = SurveyMemberTypeID  FROM SurveyMemberType WHERE SurveyMemberTypeName = 'Candidate'

				SET @qs='sID='+ LTRIM(RTRIM(STR(@SelectionID)))
				--SET @qs = @qs + '&aID=' +LTRIM(RTRIM(STR(14)))
				--SET @qs = @qs + '&uID=' +LTRIM(RTRIM(STR(@AMID)))
				SET @qs= @qs + '&smID='+ LTRIM(RTRIM(STR(@SurveyMasterID)))
				SET @qs= @qs + '&mtID='+ LTRIM(RTRIM(STR(@SurveyMemberTypeID)))
				SET @qs = @qs + '&uID=' +LTRIM(RTRIM(STR(@UserID)))
				SET @qs = @qs + '&typeID=' +LTRIM(RTRIM(STR(2)))

				--SELECT @encoded=dbo.UrlEncode([dbo].[Encrypt](@qs,'rangam','sarkar', 'SHA1', 2,'OFRna73m*aze01xY',256))
				--SELECT @encoded=[dbo].[AESEncrypt](@qs)	
				SELECT @encoded=dbo.UrlEncode([dbo].[AESEncrypt](@qs))	
				SET @SiteUrl=@SiteUrl+@ActionName+@encoded	
						
				declare @EmailText varchar(max)
				set @EmailText=@EmailBody

				SET @EmailSubject='On-boarding Experience Survey - Internal'
				
				SET @EmailText=REPLACE(@EmailText,'#ClickHereURL#',ISNULL(@SiteUrl,''))
				
				
				DECLARE @EmailTo VARCHAR(1000)=NULL
				SET @EmailTo = @AMEmail
				
				EXEC Beta_usp_IU_EmailNotificationToUser  
					@EmailTo,
					NULL,
					NULL,
					@EmailSubject,
					@EmailText,
					@FromEmailID,
					@UserID,
					@CompanyID,
					@ID OUTPUT
			END	
		END	

		-- Survey For TeamLeader

		IF(@TLEmail IS NOT NULL)
		BEGIN	
			IF(@EmailBody IS NOT NULL )
			BEGIN	
				DECLARE @amqs VARCHAR(500)=NULL,@amencoded VARCHAR(500)=NULL
				DECLARE @amSiteUrl VARCHAR(500)=NULL
				SELECT @amSiteUrl=KeyValue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=@CompanyID AND KeyText='SiteURL.CRA.Rangam'
				SET @amqs='sID='+ LTRIM(RTRIM(STR(@SelectionID)))
				--SET @amqs = @amqs + '&aID=' +LTRIM(RTRIM(STR(14)))
				SET @amqs= @amqs + '&smID='+ LTRIM(RTRIM(STR(@SurveyMasterID)))
				SET @amqs= @amqs + '&mtID='+ LTRIM(RTRIM(STR(@SurveyMemberTypeID)))
				SET @amqs = @amqs + '&uID=' +LTRIM(RTRIM(STR(@TLID)))
				SET @amqs = @amqs + '&typeID=' +LTRIM(RTRIM(STR(2)))

				--SELECT @amencoded=dbo.UrlEncode([dbo].[Encrypt](@amqs,'rangam','sarkar', 'SHA1', 2,'OFRna73m*aze01xY',256))
				--SELECT @amencoded=[dbo].[AESEncrypt](@amqs)	
				SELECT @amencoded=dbo.UrlEncode([dbo].[AESEncrypt](@amqs))	
				SET @amSiteUrl=@amSiteUrl+@ActionName+@amencoded			
				
				set @EmailText = @EmailBody

				SET @EmailSubject='On-boarding Experience Survey - Internal'
				
				SET @EmailText=REPLACE(@EmailText,'#ClickHereURL#',ISNULL(@amSiteUrl,''))
				
				SET @EmailTo = @TLEmail
				
				EXEC Beta_usp_IU_EmailNotificationToUser  
					@EmailTo,
					NULL,
					NULL,
					@EmailSubject,
					@EmailText,
					@FromEmailID,
					@UserID,
					@CompanyID,
					@ID OUTPUT
			END	
		END	

		-- Survey For Service Delivery Manager

		IF(@SDMEmail IS NOT NULL)
		BEGIN	
			IF(@EmailBody IS NOT NULL )
			BEGIN	
			
				DECLARE @sdmqs VARCHAR(500)=NULL,@sdmencoded VARCHAR(500)=NULL
				DECLARE @sdmSiteUrl VARCHAR(500)=NULL
				SELECT @sdmSiteUrl=KeyValue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=@CompanyID AND KeyText='SiteURL.CRA.Rangam'
								
				SET @sdmqs='sID='+ LTRIM(RTRIM(STR(@SelectionID)))
				--SET @sdmqs = @sdmqs + '&aID=' +LTRIM(RTRIM(STR(14)))
				SET @sdmqs= @sdmqs + '&smID='+ LTRIM(RTRIM(STR(@SurveyMasterID)))
				SET @sdmqs= @sdmqs + '&mtID='+ LTRIM(RTRIM(STR(@SurveyMemberTypeID)))
				SET @sdmqs = @sdmqs + '&uID=' +LTRIM(RTRIM(STR(@SDMID)))
				SET @sdmqs = @sdmqs + '&typeID=' +LTRIM(RTRIM(STR(2)))

				--SELECT @sdmencoded=dbo.UrlEncode([dbo].[Encrypt](@sdmqs,'rangam','sarkar', 'SHA1', 2,'OFRna73m*aze01xY',256))
				--SELECT @sdmencoded=[dbo].[AESEncrypt](@sdmqs)	
				SELECT @sdmencoded=dbo.UrlEncode([dbo].[AESEncrypt](@sdmqs))	
				SET @sdmSiteUrl=@sdmSiteUrl+@ActionName+@sdmencoded			
				
				set @EmailText=@EmailBody

				SET @EmailSubject='On-boarding Experience Survey - Internal'
				
				SET @EmailText=REPLACE(@EmailText,'#ClickHereURL#',ISNULL(@sdmSiteUrl,''))				
				
				SET @EmailTo = @SDMEmail								
				
				EXEC Beta_usp_IU_EmailNotificationToUser  
					@EmailTo,
					NULL,
					NULL,
					@EmailSubject,
					@EmailText,
					@FromEmailID,
					@UserID,
					@CompanyID,
					@ID OUTPUT
			END	
		END	
			
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

