
CREATE PROCEDURE [dbo].[Usp_SC_CaseManagement_EmailTemplatesForTicket]                 
-- ================================================================================================                                      
-- Author  : Hrishikesh Nangare                                     
-- Created on : 19/06/2024                                   
-- Description : Email Templates For Ticket                                  
-- Parameters : Usp_SC_CaseManagement_EmailTemplatesForTicket
/* 

	EXEC [Usp_SC_CaseManagement_EmailTemplatesForTicket] 
	--@CompanyID=14,
	@ClientID=4,
	@CategoryText='General',
	@RequestID=2842,
	@EntityID=241,
	@CreatedByID=1586,
	@RequestTypeID=1215,
	@StatusID=253,
	@CreatedByName='Qa Team'
*/  
    
-- Update History :                                   
 -- Updated By: Haresh Kyada                                   
 -- Updated On: 18 July @024                                    
 -- Description: Email notification for case created 
 
 -- Updated By: Hrishikesh Nangare                                  
 -- Updated On: 20 August 2024                                  
 -- Description: added while loop for getting EmailTemplate 

 -- Updated By: Hrishikesh Nangare                                   
 -- Updated On: 5/12/2024                                    
 -- Description: added parameter @CompanyID - For company wise ticketing system.  
-- =================================================================================================                  
@CompanyID TINYINT = 0
,@ClientID INT = 0    
,@CategoryText NVARCHAR(250) = ''    
,@RequestID INT = 0               
,@EntityID INT = 0              
,@CreatedByID INT = 0                
,@RequestTypeID INT = 0                
,@StatusID INT = 0                
,@CreatedByName NVARCHAR(250) =''
,@Directory NVARCHAR(10) = NULL 
--,@TenantMasterID INT = 0
                
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON; 
		DECLARE @MasterListID INT = 0;
		DECLARE @ParentClientID INT = 0;
		DECLARE @TenantMasterID INT = 0;
		DECLARE @CategoryID INT = 0;
		DECLARE @PriorityID INT = 0;
		DECLARE @RequestFrom VARCHAR(50) = NULL

		SELECT @MasterListID = StatusMasterListID 
		FROM CaseManagementMasterListEmailTemplateTxn WITH(NOLOCK) 
		WHERE StatusMasterListID = @StatusID
		AND RequestTypeID=@RequestTypeID
		--AND CompanyID = @CompanyID;

		SELECT @ParentClientID = ParentClientID 
		FROM CaseManagementClient WITH(NOLOCK) 
		WHERE ClientID = @ClientID;
		
		SELECT @TenantMasterID = TenantMasterID 
		FROM TenantMaster WITH(NOLOCK) 
		WHERE ClientID = @ParentClientID
		--AND CompanyID = @CompanyID
		AND CaseManagementClientId=@ClientID;

		SELECT @CategoryID = CaseManagementTicketCategoryMasterID 
		FROM CaseManagementTicketCategoryMaster  WITH(NOLOCK) 
		WHERE CategoryName = @CategoryText 
		AND ClientID = @ClientID;
		
		SELECT @PriorityID = PriorityID
		FROM CaseManagementRequest WITH(NOLOCK)
		WHERE RequestID = @RequestID;

		SELECT @RequestFrom = RequestFrom 
		FROM CaseManagementRequest
		WHERE RequestID = @RequestID;

		DECLARE @TenantTemplateTxnIDs TABLE (TenantTemplateTxnID INT);
		DECLARE @tbl AS TABLE(ID INT);

		DECLARE @PreparedEmailTemplates AS TABLE(
			EmailTo varchar(max), 
			EmailSubject varchar(max), 
			EmailBody varchar(max), 
			CCTo varchar(max),
			BCCTo varchar(max),
			TenantTemplateTxnID int
		);

		DECLARE @TenantTemplateLayoutTxnID AS INT = 0;  
		DECLARE @TemplateLayout VARCHAR(MAX)= NULL;
		DECLARE @EmailBody VARCHAR(MAX) = NULL; 
		DECLARE @EmailBodyReplace VARCHAR(MAX)=NULL;

		SELECT @TenantTemplateLayoutTxnID = TenantTemplateLayoutTxnID 
		FROM TenantTemplateLayoutTxn WITH(NOLOCK) 
		WHERE TenantMasterId = @TenantMasterID;

		SELECT @TemplateLayout = Layout 
		FROM TenantTemplateLayoutTxn WITH(NOLOCK) 
		WHERE TenantTemplateLayoutTxnId = @TenantTemplateLayoutTxnID;
		
		DECLARE @EmailTemplate VARCHAR(MAX)= NULL
		,@EmailSubject VARCHAR(1000)=NULL 
		,@CreatedEmail VARCHAR(100) = NULL
		,@TypeOfRequest VARCHAR(100)= NULL
		,@RequestFor VARCHAR(100)= NULL
		,@EmailAddress VARCHAR(100)= NULL
		,@EmailTo VARCHAR(1000)=NULL
		,@EmailCC VARCHAR(1000)=NULL
		,@EmailBCC VARCHAR(1000)=NULL
		,@EmailSubjectForRequester VARCHAR(1000)=NULL
		,@EmailSubjectForManager VARCHAR(1000)=NULL
		,@ManagerName VARCHAR(100) = NULL
		,@SiteLocation VARCHAR(50)= NULL
		,@StatusText VARCHAR(50)= NULL
		,@NoteText VARCHAR(MAX)= NULL
		,@NoteType INT= 0
		,@TicketDueDate DATETIME= NULL
		,@PriorityText VARCHAR(50)= NULL
		,@OwnerShipName VARCHAR(MAX)= NULL
		,@CaseName VARCHAR(MAX)= NULL
		,@CompanyEmail VARCHAR(MAX)= NULL

		DECLARE @RequestTypeTitleID INT = 0
		,@EmailLabel VARCHAR(100) = 'Email'  
		,@EmailLabelID INT= 0
		,@ZipcodeLabel VARCHAR(100) = 'Zipcode' 
		,@ZipcodeLabelID INT = 0
		,@CommunicationMethodLabel VARCHAR(100) = 'Preferred communication method' 
		,@CommunicationMethodLabelID INT= 0
		,@CommunicationMethodValue VARCHAR(20)= 0
		,@CommunicationMethod VARCHAR(20)=NULL
		,@MessageLabel VARCHAR(100) = 'Message' 
		,@MessageLabelID INT= 0
		,@Message VARCHAR(MAX)=NULL
		,@FirstNameLabel VARCHAR(20) = 'First Name' 
		,@FirstNameLabelID INT = 0  
		,@FirstName VARCHAR(100) = NULL  
		,@LastNameLabel VARCHAR(20) = 'Last Name'  
		,@LastNameLabelID INT = 0  
		,@LastName VARCHAR(100) = NULL
		,@EmailToAdmin VARCHAR(100) = NULL 
		,@EmailToExternal VARCHAR(100) = NULL
		,@AssignedToIDs VARCHAR(MAX) = NULL
		,@EmailToInternal VARCHAR(100) = NULL
		,@EmailToManager VARCHAR(100) = NULL
		,@ClientName VARCHAR(100)= 'Rangam'
		,@RangamClientID INT = 0

		DECLARE @SurveyLink VARCHAR(100) =NULL; 
		DECLARE @ContactUs VARCHAR(100) =NULL;
		DECLARE @ContactUsLink VARCHAR(100) =NULL;                
		DECLARE @ServerURL VARCHAR(100) =NULL;
		DECLARE @SiteUrl VARCHAR(250) = NULL;
		DECLARE @FacebookUrl VARCHAR(250) = NULL;
		DECLARE @TwitterUrl VARCHAR(250) = NULL;
		DECLARE @DownloadAccommodationFormLink VARCHAR(250)=NULL;			

		SELECT @RequestTypeTitleID = RequestTypeTitleID 
		FROM CaseManagementRequestTypeTitle WITH(NOLOCK) 
		WHERE RequestTypeID = @RequestTypeID
		--AND CompanyID = @CompanyID;

		SELECT @EmailLabelID = RequestTypeControlID 
		FROM CaseManagementRequestTypeControl WITH(NOLOCK) 
		WHERE Label = @EmailLabel 
		AND RequestTypeTitleID = @RequestTypeTitleID;		

		SELECT @CommunicationMethodLabelID = RequestTypeControlID 
		FROM CaseManagementRequestTypeControl WITH(NOLOCK) 
		WHERE Label = @CommunicationMethodLabel 
		AND RequestTypeTitleID = @RequestTypeTitleID;
		
		SELECT @MessageLabelID = RequestTypeControlID 
		FROM CaseManagementRequestTypeControl WITH(NOLOCK) 
		WHERE Label = @MessageLabel 
		AND RequestTypeTitleID = @RequestTypeTitleID;

		SELECT @ZipcodeLabelID = RequestTypeControlID 
		FROM CaseManagementRequestTypeControl WITH(NOLOCK) 
		WHERE Label = @ZipcodeLabel 
		AND RequestTypeTitleID = @RequestTypeTitleID;

		SELECT @Message = [Value] 
		FROM CaseManagementRequestDetail WITH(NOLOCK) 
		WHERE [Key] = @MessageLabelID AND RequestID = @RequestID; 

		SELECT @CommunicationMethodValue = [Value] 
		FROM CaseManagementRequestDetail WITH(NOLOCK) 
		WHERE [Key] = @CommunicationMethodLabelID 
		AND RequestID = @RequestID;     

		SELECT @CommunicationMethod = [Value] 
		FROM CaseManagementMasterList WITH(NOLOCK) 
		WHERE MasterListID = @CommunicationMethodValue;
		
		SELECT @OwnerShipName = OwnerShipName 
		FROM CaseManagementRequest WITH(NOLOCK) 
		WHERE RequestID=@RequestID;	

		IF(@RequestFrom = 'TA-ATS')
		BEGIN
			SELECT
				@CreatedByName = DisplayUserName,
				@CreatedEmail = UserEmail 
			FROM UserMaster WITH(NOLOCK) 
			WHERE UserID=@CreatedByID;

			SET @CreatedEmail = '('+@CreatedEmail+')';

			SELECT @CaseName = @CreatedByName;
			SELECT @CompanyEmail = @CreatedEmail;
		END
		ELSE
		BEGIN
			IF CHARINDEX('(', @OwnerShipName) > 0 AND CHARINDEX(')', @OwnerShipName) > CHARINDEX('(', @OwnerShipName)
			BEGIN
				SET @CreatedByName = LTRIM(RTRIM(SUBSTRING(@OwnerShipName, 1, CHARINDEX('(', @OwnerShipName) - 1)));

				SET @CreatedEmail = LTRIM(RTRIM(SUBSTRING(
					@OwnerShipName,
					CHARINDEX('(', @OwnerShipName) + 1,
					CHARINDEX(')', @OwnerShipName) - CHARINDEX('(', @OwnerShipName) - 1
				)));
			END
			ELSE
			BEGIN
				SET @CreatedByName = LTRIM(RTRIM(@OwnerShipName));
				SET @CreatedEmail = 'No Email';
			END

			SELECT @CaseName = @CreatedByName;

			SET @CompanyEmail = '('+@CreatedEmail+')';	
		END

		SELECT @TypeOfRequest = [Name] 
		FROM CaseManagementRequestType WITH(NOLOCK) 
		WHERE RequestTypeID = @RequestTypeID
		--AND CompanyID=@CompanyID;

		SELECT @RequestFor = [Value] 
		FROM CaseManagementMasterList WITH(NOLOCK) 
		WHERE MasterListID = @EntityID
		--AND CompanyID=@CompanyID; 

		SELECT @EmailAddress = Email 
		FROM ClientMaster WITH(NOLOCK) 
		WHERE ClientID=@ParentClientID; 
		
		SELECT @RangamClientID = ClientID 
		FROM ClientMaster WITH(NOLOCK) 
		WHERE ClientName = @ClientName;
		
		SELECT @EmailToAdmin = UserEmail 
		FROM UserMaster WITH(NOLOCK) 
		WHERE UserID IN (SELECT UserID FROM ClientUserTxn WITH(NOLOCK) WHERE ClientId = @RangamClientID) 
		AND RoleID = 1; 

		SELECT @EmailToExternal = [Value] 
		FROM CaseManagementRequestDetail WITH(NOLOCK) 
		WHERE [Key] = @EmailLabelID 
		AND RequestID = @RequestID;
		
		SELECT @AssignedToIDs = AssignedTo 
		FROM CaseManagementRequest WITH(NOLOCK) 
		WHERE RequestID = @RequestID

		--SELECT @EmailToInternal = STRING_AGG(UserEmail, ',') 
		--FROM UserMaster WITH(NOLOCK)
		--WHERE UserID IN (SELECT TRIM(value) FROM STRING_SPLIT(@AssignedToIDs, ','));

		IF @AssignedToIDs IS NOT NULL AND LTRIM(RTRIM(@AssignedToIDs)) <> ''
		BEGIN
			SELECT @EmailToInternal = STRING_AGG(UserEmail, ';') 
			FROM UserMaster
			WHERE UserID IN (
				SELECT TRIM(value) FROM STRING_SPLIT(@AssignedToIDs, ',')
			);
		END
		ELSE
		BEGIN
			SELECT @EmailToInternal = KeyValue 
			FROM AppConfig WITH(NOLOCK) 
			WHERE KeyText='CM.Default.AssignedTo';
		END

		SELECT @EmailToManager = UserEmail 
		FROM UserMaster WITH(NOLOCK) 
		WHERE UserID IN (SELECT UserID FROM ClientUserTxn WITH(NOLOCK) WHERE ClientId = @ParentClientID) 
		AND RoleID = 9;

		SELECT @SiteLocation = [Value] 
		FROM CaseManagementRequestDetail WITH(NOLOCK) 
		WHERE [Key] = @ZipcodeLabelID 
		AND RequestID = @RequestID; 

		SELECT @StatusText = [Value] 
		FROM CaseManagementMasterList WITH(NOLOCK)
		WHERE MasterListID=@MasterListID AND Name='Status'

		SELECT TOP 1 
			@NoteText = Note, 
			@NoteType = NoteType
		FROM CaseManagementRequestNote WITH(NOLOCK)
		WHERE RequestID = @RequestID
		AND CreatedOn = (
			SELECT MAX(CreatedOn)
			FROM CaseManagementRequestNote WITH(NOLOCK)
			WHERE RequestID = @RequestID
		)
		AND EXISTS (
			SELECT 1
			FROM AppConfig WITH (NOLOCK)
			WHERE KeyText = 
				CASE 
					WHEN @ClientID = 2 THEN 'SourceAbled.CM.General.NoteType'
					WHEN @ClientID = 4 THEN 'SourcePros.CM.General.NoteType'
					ELSE 'CM.General.NoteType'
				END
			AND ClientID = @ParentClientID
			AND ',' + KeyValue + ',' LIKE '%,' + LTRIM(RTRIM(NoteType)) + ',%'
		)
		ORDER BY CreatedOn DESC;

		SELECT @TicketDueDate = DueDate
		FROM CaseManagementRequest WITH(NOLOCK)
		WHERE RequestID = @RequestID

		SELECT @PriorityText = [Value] 
		FROM CaseManagementMasterList WITH(NOLOCK)
		WHERE MasterListID=@PriorityID AND Name='Priority'
				
		SELECT @ManagerName = DisplayUserName 
		FROM (SELECT TOP 1 DisplayUserName FROM UserMaster WITH(NOLOCK) 
		WHERE UserEmail like '%jnj.com%' AND RoleID = 9) AS ManagerName;
			 
		SELECT @FirstNameLabelID =  RequestTypeControlID 
		FROM CaseManagementRequestTypeControl WITH(NOLOCK) 
		WHERE Label = @FirstNameLabel 
		AND RequestTypeTitleID = @RequestTypeTitleID;

		SELECT @LastNameLabelID =  RequestTypeControlID 
		FROM CaseManagementRequestTypeControl WITH(NOLOCK) 
		WHERE Label = @LastNameLabel 
		AND RequestTypeTitleID = @RequestTypeTitleID;

		SELECT @FirstName = [Value] FROM 
		CaseManagementRequestDetail WITH(NOLOCK) 
		WHERE [Key] = @FirstNameLabelID 
		AND RequestID = @RequestID;   
		
		SELECT @LastName = [Value]
		FROM CaseManagementRequestDetail WITH(NOLOCK) 
		WHERE [Key] = @LastNameLabelID 
		AND RequestID = @RequestID; 

		DECLARE @UserName VARCHAR(200) = @FirstName + ' ' + @LastName;

		SELECT @ServerURL = KeyValue 
		FROM AppConfig WITH(NOLOCK) 
		WHERE KeyText = 'ClientPortalSiteUrl' 
		AND ClientID = @ParentClientID;     
		
		SELECT @ContactUs = KeyValue   
		FROM AppConfig WITH(NOLOCK)   
		WHERE KeyText = 'CM.ContactUsPageLink'   
		AND ClientID = @ParentClientID;  

		SET @ContactUsLink =  @ServerURL + '/contact';                  
		SET @SurveyLink = @ServerURL + '/survey/accommodation?ID=' + CAST(@RequestID AS VARCHAR(50)); 

		SELECT @SiteUrl = KeyValue 
		FROM AppConfig WITH(NOLOCK) 
		WHERE KeyText='TalentArbor.SiteUrl';

		SET @DownloadAccommodationFormLink = @SiteUrl + 'SupportTicket/Ticket/DownloadAccomodationForm';
		 
		INSERT INTO @TenantTemplateTxnIDs (TenantTemplateTxnID)
		SELECT TenantTemplateTxnID
		FROM CaseManagementMasterListEmailTemplateTxn WITH(NOLOCK) 
		WHERE StatusMasterListID = @StatusID 
			AND CategoryID = @CategoryID 
			AND EntityID = @EntityID 
			AND RequestTypeID = @RequestTypeID
			--AND CompanyID = @CompanyID;	

		DECLARE @TempTable TABLE (
			RowNum INT IDENTITY(1,1), 
			TenantTemplateTxnID INT,
			--TenantMasterId INT,
			Title NVARCHAR(255),
			Subject NVARCHAR(255),
			Body NVARCHAR(MAX),
			ForInternalUser BIT
		);

		INSERT INTO @TempTable (TenantTemplateTxnID, Title, Subject, Body, ForInternalUser)
		SELECT 
			tt.TenantTemplateTxnID, 
			--tt.TenantMasterId, 
			tt.Title,
			tt.Subject, 
			tt.Body, 
			tt.ForInternalUser
		FROM TenantTemplateTxn tt WITH(NOLOCK)
		JOIN @TenantTemplateTxnIDs tti 
		ON tt.TenantTemplateTxnID = tti.TenantTemplateTxnID;	

		DECLARE @MaxRowNum INT
		,@CurrentRowNum INT = 1;

		DECLARE @TenantTemplateTxnID INT
		--,@TenantMasterID INT
		,@Title NVARCHAR(255)
		,@Subject NVARCHAR(255)
		,@Body NVARCHAR(MAX)
		,@ForInternalUser BIT;				

		-- Get the maximum RowNum to control the loop
		SELECT @MaxRowNum = MAX(RowNum) FROM @TempTable;

		WHILE @CurrentRowNum <= @MaxRowNum
		BEGIN
			SELECT 
				@TenantTemplateTxnID = TenantTemplateTxnID,
				--@TenantMasterId = TenantMasterId,
				@Title = Title,
				@Subject = Subject,
				@Body = Body,
				@ForInternalUser = ForInternalUser
			FROM @TempTable
			WHERE RowNum = @CurrentRowNum;		

			SET @EmailBodyReplace = @Body;

			SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#RequestID#', ISNULL(@RequestID, ''));                        
			SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#EmailID#', ISNULL(@CreatedEmail, ''));                                  
			SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#CreatedBy#', ISNULL(@CreatedByName, ''));  
			SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#RequestFor#', ISNULL(@RequestFor, ''));  
			SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#Reason#', ISNULL(@TypeOfRequest, ''));  
			SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#TypeOfRequest#', ISNULL(@TypeOfRequest, ''));                                  
			SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#CommunicationMethod#', ISNULL(@CommunicationMethod, ''));                        
			SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#Message#', ISNULL(@Message, ''));                        
			SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#EmailAddress#', ISNULL(@EmailAddress, ''));
			SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#ManagerName#',ISNULL(@ManagerName, ''));
			SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#SiteLocation#', ISNULL(@SiteLocation,''));  
			SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#UserName#',ISNULL(@UserName, '')); 
			SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#SurveyLink#',ISNULL(@SurveyLink, '')); 
			SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#RangamAdmin#',ISNULL(@EmailToAdmin, '')); 

			SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#Status#',ISNULL(@StatusText, ''));
			SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#Note#',ISNULL(@NoteText, ''));
			SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#Priority#',ISNULL(@PriorityText, ''));
			SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#TicketDueDate#',ISNULL(CONVERT(VARCHAR(10), @TicketDueDate, 23), ''));
			SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#CaseName#',ISNULL(@CaseName, ''));
			SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#CompanyEmail#',ISNULL(@CompanyEmail, ''));

			SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#ContactUs#',ISNULL(@ContactUsLink,''));
			SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#ContactUsPage#',ISNULL(@ContactUs,'')); 
			SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#FormLink#',ISNULL(@DownloadAccommodationFormLink,'')); 
			
			DECLARE  @MailUrl VARCHAR(500)
			SELECT @MailUrl=Keyvalue FROM Appconfig WITH(NOLOCK) WHERE KeyText='TalentArbor.MailIconURL'
			
			SET @TemplateLayout = REPLACE(@TemplateLayout, '#link-mail-image#',ISNULL(@MailUrl,''));
			
			--SET @TemplateLayout = REPLACE(@TemplateLayout, '#link-about#',ISNULL(@SiteUrl+'Home/AboutUs',''));
			--SET @TemplateLayout = REPLACE(@TemplateLayout, '#link-press#',ISNULL(@SiteUrl+'press',''));
			SET @TemplateLayout = REPLACE(@TemplateLayout, '#link-contact#',ISNULL(@SiteUrl+'contact-us',''));
			SET @TemplateLayout = REPLACE(@TemplateLayout, '#link-privacy-policy#',ISNULL(@SiteUrl+'privacy-policy',''));
			SET @TemplateLayout = REPLACE(@TemplateLayout, '#link-terms#',ISNULL(@SiteUrl+'terms-of-use',''));	
			
			SET @EmailTemplate = REPLACE(@TemplateLayout, '#RENDER-BODY#',ISNULL(@EmailBodyReplace,''));		
			SET @EmailTemplate = REPLACE(@EmailTemplate, '#ApprovalEmailLink#',ISNULL(@SiteUrl+'SupportTicket/Ticket/Index?rID='+ltrim(rtrim(str(@RequestID))),''));
			--SET @EmailTemplate = REPLACE(@TemplateLayout, '#link-mail-image#',ISNULL(@MailUrl,'')); 			

			IF(@ForInternalUser = 1)
			BEGIN 
				SET @EmailTo=@EmailToInternal 
			END
			ELSE
			BEGIN
				IF(@Subject = 'Accommodation Form Received')
				BEGIN
					SET @EmailTo=@EmailToExternal+','+@EmailToAdmin+','+@EmailToInternal
				END
				ELSE IF(@Subject = 'Approved Accommodation Request')
				BEGIN
					SET @EmailTo=@EmailToManager+','+@EmailToInternal
				END
				ELSE
				BEGIN
					SET @EmailTo=@EmailToExternal
				END				
			END	
			
			IF(@Subject = 'Approval Needed for the Accommodation Request <#8808#>')
			BEGIN
				SET @EmailSubject = 'eMarketplace - Approval Needed for the Accommodation Request '+ CAST(@RequestID AS NVARCHAR(10)) 
			END
			ELSE IF(@Subject = 'Follow-Up on your Accommodation Request - We Value Your Feedback')
			BEGIN
				SET @EmailSubject = 'Follow-Up on your Accommodation Request '+ CAST(@RequestID AS NVARCHAR(10)) +' - We Value Your Feedback!'
			END
			ELSE IF(@Subject = 'Accommodation Request [Request ID] Successfully Closed')
			BEGIN
				SET @EmailSubject = 'Accommodation Request '+ CAST(@RequestID AS NVARCHAR(10)) +' Successfully Closed'
			END
			ELSE IF(@Subject = 'TalentArbor- Your request has been received')
			BEGIN
				SET @EmailSubject = 'TalentArbor- Your request '+ CAST(@RequestID AS NVARCHAR(10)) +' has been received'
			END
			ELSE IF(@Subject = 'TalentArbor- Your Request #RequestFor# has been Updated!')
			BEGIN
				SET @EmailSubject = 'TalentArbor- Your Request '+ CAST(@RequestID AS NVARCHAR(10)) +' has been Updated!'
			END
			ELSE
			BEGIN
				SET @EmailSubject = @Subject
			END			
					
			--SET @EmailCC=@EmailToAdmin 
			
			IF @EmailTemplate IS NOT NULL
			BEGIN 
				INSERT INTO @PreparedEmailTemplates(
					EmailTo, 
					EmailSubject, 
					EmailBody,
					CCTo, 
					BCCTo, 
					TenantTemplateTxnID
				) 
				VALUES (
					@EmailTo, 
					@EmailSubject,
					@EmailTemplate, 
					@EmailCC, 
					@EmailBcc, 
					@TenantTemplateTxnID
				)
				
				--INSERT INTO @tbl(ID)  
				--EXEC Usp_SC_CaseManagement_IU_Notification 
				--@EmailTo=@EmailTo,    
				--@EmailSubject =@EmailSubject,    
				--@EmailBody =@EmailTemplate,    
				--@CCTo  = @EmailCC,    
				--@BCCTo=@EmailBcc,
				--@TenantTemplateTxnID = @TenantTemplateTxnID
			END

			-- Increment the loop counter
			SET @CurrentRowNum = @CurrentRowNum + 1;
		END;
		
		SELECT 
			EmailTo, 
			EmailSubject, 
			EmailBody,
			CCTo, 
			BCCTo, 
			TenantTemplateTxnID FROM @PreparedEmailTemplates

		--IF (@MaxRowNum > 1)
		--BEGIN
		--	SELECT TOP 2 
		--	ECT.TenantTemplateTxnID
		--	,TTT.ForInternalUser
		--	,CSM.ServerName  
		--	,CSM.Port  
		--	,CSM.IsSSLRequired  
		--	,CSM.IsSMTPOrPOP3  
		--	,FM.Email         
		--	,FM.UserName  
		--	,FM.Password  
		--	,EmailTo=EC.EmailTo  
		--	,CC.CCTo  
		--	,BCC.BCCTo  
		--	,EC.EmailSubject  
		--	,EC.EmailBody  
		--	,IsModernAuth=CAST(1 as BIT)
		--	FROM EmailToCandidate EC WITH(NOLOCK)  
		--	INNER JOIN EmailToCandidateTenantTemplateTxn ECT
		--	ON ECT.EmailToCandidateID = EC.EmailToCandidateID
		--	INNER JOIN TenantTemplateTxn TTT
		--	ON TTT.TenantTemplateTxnID = ECT.TenantTemplateTxnID
		--	INNER JOIN FromEmailMaster FM WITH(NOLOCK)  
		--	ON FM.FromEmailID=EC.FromEmailID  
		--	INNER JOIN CompanyServerMaster CSM WITH(NOLOCK)  
		--	ON CSM.CompanyServerID=FM.CompanyServerID  
		--	LEFT JOIN EmailToCandidateCC CC WITH(NOLOCK)  
		--	ON CC.EmailToCandidateID=EC.EmailToCandidateID  
		--	LEFT JOIN EmailToCandidateBCC BCC WITH(NOLOCK)  
		--	ON BCC.EmailToCandidateID=EC.EmailToCandidateID 
		--	WHERE EC.EmailToCandidateID IN(select ID FROM @tbl) 
		--END
		--ELSE
		--BEGIN
		--	SELECT 
		--	ECT.TenantTemplateTxnID
		--	,TTT.ForInternalUser
		--	,CSM.ServerName  
		--	,CSM.Port  
		--	,CSM.IsSSLRequired  
		--	,CSM.IsSMTPOrPOP3  
		--	,FM.Email         
		--	,FM.UserName  
		--	,FM.Password  
		--	,EmailTo=EC.EmailTo  
		--	,CC.CCTo  
		--	,BCC.BCCTo  
		--	,EC.EmailSubject  
		--	,EC.EmailBody  
		--	,IsModernAuth=CAST(1 as BIT)
		--	,@TenantTemplateTxnID AS TenantTemplateTxnID
  --          ,@ForInternalUser AS ForInternalUser
		--	FROM EmailToCandidate EC WITH(NOLOCK) 
		--	INNER JOIN EmailToCandidateTenantTemplateTxn ECT
		--	ON ECT.EmailToCandidateID = EC.EmailToCandidateID
		--	INNER JOIN TenantTemplateTxn TTT
		--	ON TTT.TenantTemplateTxnID = ECT.TenantTemplateTxnID
		--	INNER JOIN FromEmailMaster FM WITH(NOLOCK)  
		--	ON FM.FromEmailID=EC.FromEmailID  
		--	INNER JOIN CompanyServerMaster CSM WITH(NOLOCK)  
		--	ON CSM.CompanyServerID=FM.CompanyServerID  
		--	LEFT JOIN EmailToCandidateCC CC WITH(NOLOCK)  
		--	ON CC.EmailToCandidateID=EC.EmailToCandidateID  
		--	LEFT JOIN EmailToCandidateBCC BCC WITH(NOLOCK)  
		--	ON BCC.EmailToCandidateID=EC.EmailToCandidateID  
		--	WHERE EC.EmailToCandidateID IN(select ID FROM @tbl)  
		--END
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling   
	END CATCH
END

GO

