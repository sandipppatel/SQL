
CREATE PROCEDURE [Beta_usp_IU_RateIncreaseRequest]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 18-05-2019
-- Description	: 
-- Parameters	: Exec Beta_usp_IU_RateIncreaseRequest  
-- =============================================
@RateIncreaseRequestID INT =0
,@EmploymentOATXNID INT =0
,@ContractorName VARCHAR(150)=NULL
,@SupplierName VARCHAR(150)=NULL
,@CurrentManager VARCHAR(150)=NULL
,@CurrentRate NUMERIC(18,2)=NULL
,@RequestedRate NUMERIC(18,2)=NULL
,@RateIncreasePercentage NUMERIC(18,2)=NULL
,@LastRateIncreaseDate DATETIME=NULL
,@Comments VARCHAR(1000)=NULL
,@ModifiedDateByCandidate DATETIME=NULL
,@ApprovedOn DATETIME=NULL
,@SendMailToAccountMgr BIT=0
,@ApprovedBy INT=0
,@RateIncreaseStatus INT=0
,@IsSubmitByCandidate BIT=0
,@CompanyID TINYINT=0		
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		IF @EmploymentOATXNID<>0 AND @RateIncreaseRequestID=0
			BEGIN
				INSERT  INTO RateIncreaseRequest
					(EmploymentOATXNID
					,ContractorName
					,SupplierName
					,CurrentManager
					,CurrentRate
					,RequestedRate
					,RateIncreasePercentage
					,LastRateIncreaseDate
					,Comments
					,CreatedDate
					,ModifiedDateByCandidate
					,ApprovedOn
					,CompanyID)
				VALUES (@EmploymentOATXNID
					,@ContractorName
					,@SupplierName
					,@CurrentManager
					,@CurrentRate
					,@RequestedRate
					,@RateIncreasePercentage
					,@LastRateIncreaseDate
					,@Comments
					,GETDATE()
					,@ModifiedDateByCandidate
					,@ApprovedOn
					,@CompanyID) 
				SET @RateIncreaseRequestID=IDENT_CURRENT('RateIncreaseRequest')
			END
		ELSE IF @EmploymentOATXNID<>0 AND @RateIncreaseRequestID<>0
			BEGIN
				UPDATE RateIncreaseRequest
				SET EmploymentOATXNID=@EmploymentOATXNID
					,ContractorName=@ContractorName
					,SupplierName=@SupplierName
					,CurrentManager=@CurrentManager
					,CurrentRate=@CurrentRate
					,RequestedRate=@RequestedRate
					,RateIncreasePercentage=@RateIncreasePercentage
					,LastRateIncreaseDate=@LastRateIncreaseDate
					,Comments=@Comments
					,ModifiedDateByCandidate=@ModifiedDateByCandidate
					,ApprovedOn=@ApprovedOn
					,ApprovedBy=@ApprovedBy
					,RateIncreaseStatus=@RateIncreaseStatus
					,SendMailToAccountMgr=@SendMailToAccountMgr
				WHERE RateIncreaseRequestID=@RateIncreaseRequestID
			END
		--Send Mail to HR and AM 
		

		IF @IsSubmitByCandidate=1
			BEGIN
				EXEC Beta_usp_Insert_RateIncrease_Notification_ToUser @EmploymentOATXNID,@RateIncreaseRequestID
			END
		SELECT @RateIncreaseRequestID			
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling		
	END CATCH;
END

GO

