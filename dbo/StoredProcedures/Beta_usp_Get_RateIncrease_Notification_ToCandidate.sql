CREATE PROCEDURE [Beta_usp_Get_RateIncrease_Notification_ToCandidate] 
/*
Author		: HARESH KYADA
Created On	: 05/17/2019
Description	: Get the Emial Template for Rate Increase Mail To consulatnats
Parameters	: EXEC  [dbo].[Beta_usp_Get_RateIncrease_Notification_ToCandidate] 


--Updated By : Sweta Rana
-- Desc: Way to get User details
-- replace UserWorkPhone  	
*/
@RateIncreaseRequestID INT = 0	
,@UserID INT=0
,@ClientAccountTypeID INT
,@CompanyID TINYINT=0		
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		--=====CHECK CHECK CRA FROM OLD SOURCE PROS OR NEW 
		
		DECLARE @CandidateName VARCHAR(150)=NULL
		DECLARE @CandidateEmail VARCHAR(255)=NULL
		DECLARE @RequirementID int=0
		DECLARE @CandidateID INT=0				
		DECLARE @SiteUrl VARCHAR(500)=NULL
		
		SELECT @SiteUrl=KeyValue from AppConfig where KeyText='SiteURL.Old' AND CompanyID=@CompanyID

		SET @SiteUrl=@SiteUrl+'Acknowledge/RateIncreaseRequest?key=';
		
		
		
		SELECT @CandidateID=S.CandidateID
			,@CandidateName=CM.FirstName
			,@CandidateEmail=CM.Email
			,@RequirementID=S.RequirementID
		FROM RateIncreaseRequest RIR WITH(NOLOCK)	
		INNER JOIN EmploymentOfferAcceptedTXN eTxn WITH(NOLOCK)
			ON RIR.EmploymentOATXNID=eTxn.EmploymentOATXNID
		INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)
			ON oTxn.OfferAcceptedTXNID=eTxn.OfferAcceptedTXNID
		INNER JOIN MultipleSelection MS WITH(NOLOCK)
			ON MS.MultipleSelectionID=oTxn.MultipleSelectionID
		INNER JOIN Selection S WITH(NOLOCK) 
			ON S.SelectionID=MS.SelectionID
		INNER JOIN CandidateMaster CM WITH(NOLOCK)
			ON CM.CandidateID=S.CandidateID
		WHERE RIR.RateIncreaseRequestID=@RateIncreaseRequestID
			AND RIR.CompanyID=@CompanyID
	
		---========== SET Right To Represent Url================================

		DECLARE @qs VARCHAR(500)=NULL,@encoded VARCHAR(500)=NULL
		SET @qs=LTRIM(RTRIM(STR(@RateIncreaseRequestID)))
		--SELECT @encoded=dbo.UrlEncode([dbo].[Encrypt](@qs,'rangam','sarkar', 'SHA1', 2,'OFRna73m*aze01xY',256))	
		--SELECT @encoded=[dbo].[AESEncrypt](@qs)	
		SELECT @encoded=dbo.UrlEncode([dbo].[AESEncrypt](@qs))	
		SET @SiteUrl=@SiteUrl+@encoded

		DECLARE @EmailBody VARCHAR(max)=NULL
		DECLARE @EmailSubject VARCHAR(200)=NULL
		DECLARE @FromEmailID INT=0
		DECLARE @Ext VARCHAR(5)=NULL
		DECLARE @CurrentUserEmail VARCHAR(255)=NULL
		DECLARE @CurrentUserName VARCHAR(50)=''
		DECLARE @LoginUserEmail VARCHAR(50)=''
		DECLARE @UserCellNo VARCHAR(20)=NULL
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

		

		INSERT INTO #UserTemp EXEC Beta_usp_Get_UserSignatureByUserID @UserID,@CompanyID,@ClientAccountTypeID

		SELECT 
			@Ext=Extension
			,@FromEmailID=FromEmailID
			,@CurrentUserEmail=CurrentUserEmail
			,@CurrentUserName=CurrentUserName 
			,@LoginUserEmail=LoginUserEmail
			,@UserCellNo=UserCellNo
			,@UserWorkPhone=UserWorkPhone
			FROM #UserTemp


		
		IF @ClientAccountTypeID=2
			BEGIN
				SET @EmailSubject='Fill up the rate increase request form'
				SELECT @EmailBody=ViewContent FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/talonRateIncrease.cshtml'
					AND CompanyID=@CompanyID
			END
		ELSE 
			BEGIN
				SET @EmailSubject='Fill up the rate increase request form'
				SELECT @EmailBody=ViewContent FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/RateIncrease.cshtml'
					AND CompanyID=@CompanyID				
			END
			
		IF(@EmailBody IS NOT NULL )
			BEGIN
				
				SET @EmailBody=REPLACE(@EmailBody,'#CandidateName#',ISNULL(@CandidateName,''))
				SET @EmailBody=REPLACE(@EmailBody,'#pageLink#',ISNULL(@SiteUrl,''))
				SET @EmailBody=REPLACE(@EmailBody,'#ExtNo#','Ext:'+ ISNULL(@Ext,''))
				SET @EmailBody=REPLACE(@EmailBody,'#UserEmail#',ISNULL(@CurrentUserEmail,''))
				SET @EmailBody=REPLACE(@EmailBody,'#UserName#',ISNULL(@CurrentUserName,''))
				--SET @EmailBody=REPLACE(@EmailBody,'#UserWorkPhone#',ISNULL(@UserWorkPhone,''))
				SET @EmailBody=REPLACE(@EmailBody,'#UserDirectPhone#',CASE WHEN @UserWorkPhone IS NOT NULL AND @UserWorkPhone<>'908-704-8843' THEN '<b>Direct Phone :</b>'+@UserWorkPhone ELSE '' END)
				
				SELECT CandidateID=@CandidateID
					,RequirementID=@RequirementID
					,EmailTo=@CandidateEmail
					,EmailSubject=@EmailSubject
					,EmailBody=@EmailBody
					,BCCTo=NULL
					,EmailSentTypeID=1 --general EMail to candidate
					,EmailForward=@CurrentUserEmail
					,FromEmailID=@FromEmailID				
			END		
			
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

