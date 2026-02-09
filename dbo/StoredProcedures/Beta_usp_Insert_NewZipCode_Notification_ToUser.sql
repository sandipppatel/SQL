


CREATE PROCEDURE [dbo].[Beta_usp_Insert_NewZipCode_Notification_ToUser] 
/*
Author		: Shailesh Desai
Created On	: 11/Feb/2023
Description	: Insert_ZipCode_Notification_ToUser...............
Parameters	: EXEC  [dbo].[Beta_usp_Insert_NewZipCode_Notification_ToUser] 5413740,1081,1	
Comment		: Shailesh Desai -Changed the site url On 06 JAN 2023							
*/

@CompanyID INT = 0
,@UserID INT = 0
,@ZipcodeID INT = 0

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON


		DECLARE @EmailBody NVARCHAR(max)=NULL

		DECLARE @FromEmailID INT=0
		DECLARE @CountryCompanyID INT=0
		DECLARE @Ext VARCHAR(5)=NULL
		DECLARE @CurrentUserEmail VARCHAR(255)=NULL
		DECLARE @CurrentUserName VARCHAR(50)=''
		DECLARE @LoginUserEmail VARCHAR(50)=''
		DECLARE @careersiteurl VARCHAR(250)=''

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
		 AND UM.CompanyID=1

		 SELECT @CountryCompanyID = CompanyID FROM dbo.CountryMaster WITH (NOLOCK) WHERE CountryID = @CompanyID

		 DECLARE @EmailToCandidateID INT= 0,			 
			 @SourceProsUrl varchar(500);
			SELECT @SourceProsUrl=KeyValue from AppConfig where CompanyID = @CountryCompanyID and KeyText='SiteUrl.AdminSide' 

			SET @SourceProsUrl = @SourceProsUrl + 'Zipcode/Details/' + CAST(@ZipcodeID AS varchar(50))

		SELECT @EmailBody = ViewContent
             FROM ViewMaster WITH (NOLOCK)
             WHERE ViewPath = '/Views/MailTemplate/Newzipcodeaddedats.cshtml'
             AND CompanyID = 1;


		-- Requirement and Candidate Details 
		DECLARE @Source varchar(500) = null;
		SELECT @Source = Source  FROM ZipcodeAddTXnHistory WITH(NOLOCK) WHERE ZipcodeID = @ZipcodeID
			
            DECLARE @Subject VARCHAR(50)= NULL;
            DECLARE @EmailTo VARCHAR(1000)= NULL;
			DECLARE @EmailCC VARCHAR(1000)= NULL;	

			SELECT @EmailTo = KeyValue From AppConfig WHERE KeyText = 'RCI.Career.ZipcodeEmail' --AND CompanyID = @CompanyID			
		
			IF(@EmailBody IS NOT NULL)
			BEGIN				
				DECLARE @EmailText NVARCHAR(MAX)
				SET @EmailText=@EmailBody

				SET @Subject = 'Zip code entered by user from ATS';
					
				SET @EmailText=REPLACE(@EmailText,'#SourceprosLink#',ISNULL(@SourceProsUrl,''))	
				SET @EmailText=REPLACE(@EmailText,'#Source#',ISNULL(@Source,''))	
							
				
				DECLARE @EID INT=0
				EXEC Beta_usp_IU_EmailNotificationToUser  
					@EmailTo,
					null,
					null,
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

