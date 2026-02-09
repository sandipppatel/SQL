CREATE PROCEDURE [Beta_usp_Get_ProfileCreated_Notification_ToCandidate] 
/*
Author		: HARESH KYADA
Created On	: 05/17/2019
Description	: Get the Emial Template for Rate Increase Mail To consulatnats
Parameters	: EXEC  [dbo].[Beta_usp_Get_RateIncrease_Notification_ToCandidate] 	
*/
@CandidateID INT = 0	
,@UserID INT=0
,@CompanyID TINYINT=0		
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		DECLARE @ClientAccountTypeID INT

		IF @CompanyID=1
			BEGIN
				SET @ClientAccountTypeID=1
			END
		ELSE
			BEGIN
				SELECT TOP 1 @ClientAccountTypeID=ClientAccountTypeID 
					FROM UserCompanyTxn where UserID=@UserID AND CompanyID=@CompanyID
			END
		--=====CHECK CHECK CRA FROM OLD SOURCE PROS OR NEW 
		
		DECLARE @CandidateName VARCHAR(150)=NULL
		DECLARE @CandidateEmail VARCHAR(255)=NULL
		DECLARE @RequirementID int=0
		DECLARE @SiteUrl VARCHAR(500)=NULL
		
		SELECT @SiteUrl=KeyValue from AppConfig where KeyText='SiteURL.Old' AND CompanyID=@CompanyID

		--SET @SiteUrl=@SiteUrl+'Acknowledge/RateIncreaseRequest?key=';
		
		
		
		SELECT @CandidateID=CM.CandidateID
			,@CandidateName=CM.FirstName
			,@CandidateEmail=CM.Email			
		FROM  CandidateMaster CM WITH(NOLOCK)
			
		WHERE CM.CandidateID=@CandidateID
			AND CM.CompanyID=@CompanyID
	
		---========== SET Right To Represent Url================================

		DECLARE @qs VARCHAR(500)=NULL,@encoded VARCHAR(500)=NULL
		SET @qs=LTRIM(RTRIM(STR(@CandidateID)))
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

		SELECT @Ext=Extension,
			@FromEmailID=FM.FromEmailID,
			@CurrentUserEmail=FM.Email,
			@CurrentUserName=UM.DisplayUserName 
			,@LoginUserEmail=um.UserEmail
			,@UserCellNo=um.CellPhone
		FROM UserMaster UM WITH(NOLOCK)
		INNER JOIN UserCompanyTxn uct WITH(NOLOCK)
			ON uct.UserID=um.UserID 
		INNER JOIN FromEmailMaster FM WITH(NOLOCK)
			ON uct.FromEmailID=FM.FromEmailID AND FM.IsActive=1				
		 WHERE UM.UserID=@UserID 
			AND uct.ClientAccountTypeID=@ClientAccountTypeID 
			AND uct.CompanyID=@CompanyID

		
		
		SET @EmailSubject='Profile is created'
		SELECT @EmailBody=ViewContent FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/NewProfileCreated.cshtml'
		AND CompanyID=@CompanyID				
		
			
		IF(@EmailBody IS NOT NULL )
			BEGIN				
				SET @EmailBody=REPLACE(@EmailBody,'#CandidateName#',ISNULL(@CandidateName,''))
				SET @EmailBody=REPLACE(@EmailBody,'#pageLink#',ISNULL(@SiteUrl,''))
				SET @EmailBody=REPLACE(@EmailBody,'#ExtNo#','Ext:'+ ISNULL(@Ext,''))
				SET @EmailBody=REPLACE(@EmailBody,'#UserEmail#',ISNULL(@CurrentUserEmail,''))
				SET @EmailBody=REPLACE(@EmailBody,'#UserName#',ISNULL(@CurrentUserName,''))
				
				
				DECLARE @EmailToCandidateID table(IDs INT)
				INSERT INTO @EmailToCandidateID
				EXEC [dbo].[Beta_usp_IU_EmailToCandidate]
				  @FromEmailID = @FromEmailID,
				  @EmailTo = @CandidateEmail,
				  @EmailSubject = @EmailSubject,
				  @EmailBody =@EmailBody,
				  @EmailSentTypeID = 1,
				  @CandidateID = @CandidateID,
				  @RequirementID = 0,
				  @UserID = @UserID,
				  @EmailReceiveFromSvcID = 0,
				  @EmailStatusID = 0,
				  @IsInstantMail = 0,
				  @CompanyID = @CompanyID;
			END		
			
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

