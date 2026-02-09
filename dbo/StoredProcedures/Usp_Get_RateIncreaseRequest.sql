CREATE PROCEDURE [dbo].[Usp_Get_RateIncreaseRequest]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 18-01-2016
	-- =============================================
	@RateIncreaseRequestID INT =0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
					SELECT RateIncreaseRequestID
							,EmploymentOATXNID
							,ContractorName
							,SupplierName
							,CurrentManager
							,CurrentRate
							,RequestedRate
							,RateIncreasePercentage
							,LastRateIncreaseDate=CONVERT(VARCHAR(15),LastRateIncreaseDate,101) 
							,Comments
							,CreatedDate=CONVERT(VARCHAR(15),RIR.CreatedDate,101) 
							,ModifiedDateByCandidate=CONVERT(VARCHAR(15),ModifiedDateByCandidate,101) 
							,ApprovedOn=CONVERT(VARCHAR(15),ApprovedOn,101) 
							,SendMailToAccountMgr
							,ApprovedBy
							,RateIncreaseStatus 
							,UM.DisplayUserName
							FROM RateIncreaseRequest RIR WITH(NOLOCK)
								LEFT JOIN UserMaster UM ON UM.UserID=RIR.ApprovedBy
						WHERE RateIncreaseRequestID=@RateIncreaseRequestID
					
			
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling		
	END CATCH;
END

GO

