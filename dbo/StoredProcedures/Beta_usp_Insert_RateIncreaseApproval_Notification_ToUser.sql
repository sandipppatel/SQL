CREATE PROCEDURE [Beta_usp_Insert_RateIncreaseApproval_Notification_ToUser] 
/*
Author		: Haresh Kyada
Created On	: 16-05-2019
Description	: Email to User When consultants submit the rate increase request
Parameters	: EXEC  [dbo].[Beta_usp_Insert_RateIncreaseApproval_Notification_ToUser] 3065,1,1081,1								
*/
@RateIncreaseRequestID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		DECLARE @Subject VARCHAR(100)=NULL
		DECLARE @Name VARCHAR(150)= NULL;
        DECLARE @RequirementCode VARCHAR(150)= NULL;
        DECLARE @ClientName VARCHAR(150)= NULL;             
        DECLARE @BillRateFromClient VARCHAR(15)= NULL;                       
		DECLARE @PayRateToCandidate VARCHAR(15)= NULL;
        DECLARE @PayRateTypeText VARCHAR(50)= NULL;
		DECLARE @UserEmail VARCHAR(255)= NULL;
		DECLARE @DisplayUserName VARCHAR(100)=NULL		
		DECLARE @CompanyID TINYINT=0
		
		SELECT @Name=CONCAT(CM.FirstName,' ',CM.LastName)
			,@RequirementCode= RM.RequirementCode
			,@ClientName=client.ClientName
			,@BillRateFromClient=LTRIM(RTRIM(CONVERT(VARCHAR(20),(ISNULL(OAM.BillRateFromClient,0)))))
			,@PayRateToCandidate=LTRIM(RTRIM(CONVERT(VARCHAR(20),(ISNULL(OAM.PayRateToCandidate,0)))))
			,@PayRateTypeText= ptm.PayRateTypeText
			,@UserEmail= um.UserEmail
			,@DisplayUserName=um.DisplayUserName
			,@CompanyID=RIR.CompanyID			
		FROM RateIncreaseRequest RIR WITH(NOLOCK)
			INNER JOIN EmploymentOfferAcceptedTXN eTxn WITH(NOLOCK)
				ON eTxn.EmploymentOATXNID=RIR.EmploymentOATXNID
			INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)
				ON oTxn.OfferAcceptedTXNID=eTxn.OfferAcceptedTXNID
			INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK)
				ON OAM.OfferAcceptedID=oTxn.OfferAcceptedID
			INNER JOIN PayRateTypeMaster PTM WITH(NOLOCK)
				ON PTM.PayRateTypeID=OAM.PayRateTypeID
			INNER JOIN MultipleSelection MS WITH(NOLOCK)
				ON Ms.MultipleSelectionID=oTxn.MultipleSelectionID
			INNER JOIN Selection S WITH(NOLOCK) 
				ON s.SelectionID=MS.SelectionID
			INNER JOIN RequirementMaster RM WITH(NOLOCK)
				ON RM.RequirementID=S.RequirementID
			INNER JOIN RequirementUserTxn RUT WITH(NOLOCK) 
				ON RM.RequirementID=RUT.RequirementID
			INNER JOIN UserMaster UM WITH(NOLOCK)
				ON UM.UserID=RUT.AccountManager 				
			INNER JOIN ClientMaster client WITH(NOLOCK)
				ON client.ClientID=RM.ClientID
			INNER JOIN CandidateMaster CM WITH(NOLOCK)
				ON cm.CandidateID=S.CandidateID
			WHERE RateIncreaseRequestID=@RateIncreaseRequestID

		DECLARE @SiteUrl VARCHAR(500)=NULL
		
		SELECT @SiteUrl=KeyValue from AppConfig where KeyText='SiteURL.Old' AND CompanyID=@CompanyID

		SET @SiteUrl=@SiteUrl+'Acknowledge/RateRequestApproved?key=';
		
		DECLARE @qs VARCHAR(500)=NULL,@encoded VARCHAR(500)=NULL

		SET @qs=LTRIM(RTRIM(STR(@RateIncreaseRequestID)))
		--SELECT @encoded=dbo.UrlEncode([dbo].[Encrypt](@qs,'rangam','sarkar', 'SHA1', 2,'OFRna73m*aze01xY',256))
		--SELECT @encoded=[dbo].[AESEncrypt](@qs)		
		SELECT @encoded=dbo.UrlEncode([dbo].[AESEncrypt](@qs))
		SET @SiteUrl=@SiteUrl+@encoded

		DECLARE @EmailBody VARCHAR(max)=NULL

		DECLARE @FromEmailID INT=1 --auto generate email
		DECLARE @UserID INT=55 --auto generate email
		
		IF @CompanyID>0
			BEGIN
				SELECT @EmailBody = ViewContent
				FROM ViewMaster WITH (NOLOCK)
				WHERE ViewPath = '/Views/MailTemplate/RateIncreaseRequestApprovalMailToAM.cshtml'
					AND CompanyID = @CompanyID;
							
				IF(@EmailBody IS NOT NULL)
					BEGIN					
						SET @Subject = 'Rate increase request';
						
						SET @EmailBody=REPLACE(@EmailBody,'#CandidateName#',ISNULL(@Name,''))
						SET @EmailBody=REPLACE(@EmailBody,'#Clientname#',ISNULL(@ClientName,''))
						SET @EmailBody=REPLACE(@EmailBody,'#Reqcode#',ISNULL(@RequirementCode,''))
						SET @EmailBody=REPLACE(@EmailBody,'#BillRate#',ISNULL(@BillRateFromClient,''))
						SET @EmailBody=REPLACE(@EmailBody,'#PayRate#',ISNULL(@PayRateToCandidate,''))
						SET @EmailBody=REPLACE(@EmailBody,'#PayRateType#',ISNULL(@PayRateTypeText,''))
						SET @EmailBody=REPLACE(@EmailBody,'#pageLink#',ISNULL(@SiteUrl,''))
						
						DECLARE @EID INT=0
						EXEC Beta_usp_IU_EmailNotificationToUser  
							@UserEmail,
							NULL,
							NULL,
							@Subject,
							@EmailBody,
							@FromEmailID,
							@UserID,
							@CompanyID,
							@EID OUTPUT
					END
			END
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

