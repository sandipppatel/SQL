


CREATE PROCEDURE [Beta_usp_Insert_RateIncrease_Notification_ToUser] 
/*
Author		: Haresh Kyada
Created On	: 16-05-2019
Description	: Email to User When consultants submit the rate increase request
Parameters	: EXEC  [dbo].[Beta_usp_Insert_RCCaseStatus_Notification_ToUser] 3065,1,1081,1								
*/
@EmploymentOATXNID INT = 0
,@RateIncreaseRequestID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		DECLARE @Subject VARCHAR(100)=NULL

		DECLARE @ContractorName VARCHAR(150)= NULL;
        DECLARE @SupplierName VARCHAR(150)= NULL;
        DECLARE @CurrentManager VARCHAR(150)= NULL;             
        DECLARE @CurrentRate VARCHAR(15)= NULL;                       
		DECLARE @RequestedRate VARCHAR(15)= NULL;
        DECLARE @LastRateIncreaseDate VARCHAR(50)= NULL;
		DECLARE @RateIncreasePercentage VARCHAR(10)= NULL;
		DECLARE @Comments VARCHAR(1000)=NULL
		DECLARE @CompanyID TINYINT=0
		DECLARE @EmailTo VARCHAR(500)=NULL
		SELECT @ContractorName=ContractorName
			,@SupplierName=SupplierName
			,@CurrentManager=CurrentManager
			,@CurrentRate=CurrentRate
			,@RequestedRate=RequestedRate
			,@RateIncreasePercentage=RateIncreasePercentage
			,@LastRateIncreaseDate=LastRateIncreaseDate
			,@Comments=Comments
			,@CompanyID=RIR.CompanyID
			,@EmailTo=UMAM.UserEmail
			,@EmailTo=CASE WHEN @EmailTo IS NOT NULL THEN CONCAT(@EmailTo,';',umtl.UserEmail) 
				ELSE UMTL.UserEmail END
		FROM RateIncreaseRequest RIR WITH(NOLOCK)
			INNER JOIN EmploymentOfferAcceptedTXN eTxn WITH(NOLOCK)
				ON RIR.EmploymentOATXNID=eTxn.EmploymentOATXNID
			INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)
				ON oTxn.OfferAcceptedTXNID=eTxn.OfferAcceptedTXNID
			INNER JOIN MultipleSelection MS WITH(NOLOCK)
				ON MS.MultipleSelectionID=oTxn.MultipleSelectionID
			INNER JOIN Selection S WITH(NOLOCK) 
				ON S.SelectionID=MS.SelectionID
			INNER JOIN RequirementMaster RM WITH(NOLOCK)
				ON RM.RequirementID=S.RequirementID
			LEFT JOIN RequirementUserTxn RUT ON 
				RUT.RequirementID=RM.RequirementID
			LEFT JOIN UserMaster UMAM WITH(NOLOCK)
				ON UMAM.UserID=RUT.AccountManager
			LEFT JOIN UserMaster UMTL WITH(NOLOCK)
				ON UMTL.UserID=RUT.TeamLead

		WHERE RateIncreaseRequestID=@RateIncreaseRequestID


		DECLARE @EmailBody VARCHAR(max)=NULL

		DECLARE @FromEmailID INT=1 --auto generate email
		DECLARE @UserID INT=55 --auto generate email
		
		
		SELECT @Emailto=CONCAT(@EmailTo,';', KeyValue) FROM Appconfig WITH(NOLOCK) 
		WHERE KeyText='RCI.RateIncrease.EmailTo' AND CompanyID=@CompanyID
		
		IF @CompanyID>0
			BEGIN
				SELECT @EmailBody = ViewContent
				FROM ViewMaster WITH (NOLOCK)
				WHERE ViewPath = '/Views/MailTemplate/InternalRateRequestToHR.cshtml'
					AND CompanyID = @CompanyID;
							
				IF(@EmailBody IS NOT NULL)
					BEGIN					
						SET @Subject = 'Rate increase request form FILLED by candidate';
						
						SET @EmailBody=REPLACE(@EmailBody,'#ContractorName#',ISNULL(@ContractorName,''))
						SET @EmailBody=REPLACE(@EmailBody,'#SupplierName#',ISNULL(@SupplierName,''))
						SET @EmailBody=REPLACE(@EmailBody,'#CurrentManager#',ISNULL(@CurrentManager,''))
						SET @EmailBody=REPLACE(@EmailBody,'#CurrentRate#',ISNULL(@CurrentRate,''))
						SET @EmailBody=REPLACE(@EmailBody,'#RequestedRate#',ISNULL(@RequestedRate,''))
						SET @EmailBody=REPLACE(@EmailBody,'#RateIncreasePercentage#',ISNULL(@RateIncreasePercentage,''))
						SET @EmailBody=REPLACE(@EmailBody,'#LastRateIncreaseDate#',ISNULL(@LastRateIncreaseDate,''))
						SET @EmailBody=REPLACE(@EmailBody,'#Comments#',ISNULL(@Comments,''))

						DECLARE @EID INT=0
						EXEC Beta_usp_IU_EmailNotificationToUser  
							@EmailTo,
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

