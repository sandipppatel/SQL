CREATE PROCEDURE [Beta_usp_Consultanst_Notification_For_Update_Details] 
/*
Author		:	Haresh Kyada
Created ON.	:	20/03/2020
Description :	Consultants detail updated then send mail to HR/Payroll
*/
 @CandidateID INT = 0
,@FirstName VARCHAR(255) = NULL
,@LastName VARCHAR(255) = NULL
,@Email VARCHAR(255) = NULL
,@Home VARCHAR(15) = NULL
,@Mobile VARCHAR(15) = NULL
,@Address1 VARCHAR(200) = NULL
,@ZIPCode NVARCHAR(15) = NULL
,@ZIPCodeID INT = 0
,@UserID int=0
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
			 
	DECLARE @CandidateIsHired INT=0
	,@EmailTo VARCHAR(500)
	,@EmailBcc VARCHAR(500)
	,@EmailText VARCHAR(MAX)
	,@UserName VARCHAR(50)
	,@SiteUrl VARCHAR(255)
	,@CompanyID INT=1
	SELECT @CandidateIsHired =CandidateID FROM vw_HiredCandidateList hired 
	WHERE hired.CandidateID = @CandidateID

	IF(@CandidateIsHired>0)
		BEGIN

			SELECT @EmailText=ViewContent FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/HiredProfileUpdate.cshtml'
			AND CompanyID=@CompanyID

			SELECT @EmailTo=KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText='ProfileUpdate.Internal.EmailTo'
			AND CompanyID=@CompanyID

			SELECT @EmailBcc=KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText='ProfileUpdate.Internal.EmailBcc'
			AND CompanyID=@CompanyID

			SELECT @SiteUrl=KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText=' SiteURL'
			AND CompanyID=@CompanyID

			SET  @SiteURL=@SiteUrl+'Candidate/Details/'+ltrim(rtrim(str(@CandidateIsHired)))
			SELECT @UserName=DisplayUserName FROM UserMaster WITH(NOLOCK) WHERE UserID=@UserID
			

			SET @EmailText=REPLACE(@EmailText,'#CandidateName#',ISNULL(CONCAT(@FirstName,@LastName),''))
			SET @EmailText=REPLACE(@EmailText,'#Mobile#',ISNULL(isnull(stuff(stuff(isnull(@mobile,''), 4, 0, '-'), 8, 0, '-'),''),''))
			SET @EmailText=REPLACE(@EmailText,'#Home#',isnull(stuff(stuff(isnull(@Home,''), 4, 0, '-'), 8, 0, '-'),''))
			SET @EmailText=REPLACE(@EmailText,'#Address#',isnull(@Address1,'') + ' '+ isnull(@ZipCode,''))
			SET @EmailText=REPLACE(@EmailText,'#CandidateEmail#',ISNULL(@Email,''))
			SET @EmailText=REPLACE(@EmailText,'#UpdateBy#',ISNULL(@UserName,''))			
			SET @EmailText=REPLACE(@EmailText,'#Email#',ISNULL(@Email,''))
			SET @EmailText=REPLACE(@EmailText,'#ProfileUrl#',ISNULL(@SiteURL,'#'))

			DECLARE @IsUpdate BIT=0

			IF NOT EXISTS(SELECT 1 FROM CandidateMaster WITH(NOLOCK) WHERE Email=@Email and CandidateID=@CandidateIsHired)
				BEGIN
					SET @IsUpdate=1
				END
			ELSE IF NOT EXISTS(SELECT 1 FROM CandidateMaster WITH(NOLOCK) WHERE Mobile=@Mobile and CandidateID=@CandidateIsHired)
				BEGIN
					PRINT 'mobile is changed'
					SET @IsUpdate=1
				END
			ELSE IF NOT EXISTS(SELECT 1 FROM CandidateMaster WITH(NOLOCK) WHERE Home=@Home and CandidateID=@CandidateIsHired)
				BEGIN
					PRINT 'Home is changed'
					SET @IsUpdate=1
				END
			ELSE 
				BEGIN
					DECLARE @addID INT,@ZipID int,@newZipID int=0,@add1 varchar(500)
					SELECT @addID=AddressID FROM CandidateContactTxn WITH(NOLOCK) WHERE CandidateID=@CandidateIsHired
				
					SELECT @add1=Address1,@newZipID=ZIPCodeID FROM AddressMaster WITH(NOLOCK) WHERE addressid=@addID

					IF(@ZIPCodeID = 0)
					BEGIN
						SELECT @ZipID=ZIPCodeID FROM ZIPCodeMaster WITH(NOLOCK)	WHERE ZIPCode=@ZipCode
					END
					ELSE
					BEGIN
						SET @ZipID = @ZIPCodeID
					END
				
					IF (@ZipID<>@newZipID or @Address1<>@add1)
						BEGIN
							PRINT 'address is changed'
							SET @IsUpdate=1
						END
				END

			IF(@IsUpdate=1 AND @EmailText IS NOT NULL)
				BEGIN
					DECLARE @EmailNotificationToUserID INT=0
					EXEC Beta_usp_IU_EmailNotificationToUser 
						@EmailTo=@EmailTo,
						@EmailBCC =@EmailBcc,
						@EmailCC =NULL,
						@EmailSubject ='Consultants details updated in Sourcepros',
						@EmailBody =@EmailText,
						@FromEmailID =1,
						@SenderUserID=55,--default auto generated user due to not allowed NULL
						@CompanyID=@CompanyID,
						@ID = @EmailNotificationToUserID OUTPUT

				END
		END

  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

