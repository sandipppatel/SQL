
CREATE PROCEDURE [usp_Get_FinanceClientMasterDetail]
	-- =============================================
	-- Author		: Shailesh Desai  
	-- Create date	: 27-05-2019
	-- Description	: Finance Client Detail] for individual
	-- Parameters	: Exec [usp_Get_FinanceClientMasterDetail] @FinanceClientID = 1
	-- =============================================
	
	@FinanceClientID  INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT FCM.FinanceClientID
			,FCM.ClientName
			,FCM.Weekend
			,FCM.ShortName
			,FCM.IsActive
			,FCM.ClientPortalID
			,FCM.InvoiceTypeID
			,FCM.OTMultiplier
			,FCM.PayrateOTMultiplier
			,CTRC.CandidatePendingTimeSheetReminderDay AS CandidateReminderDay
			,CTRC.HMApprovedTimeSheetReminderDay AS HMReminderDay
		FROM FinanceClientMaster FCM WITH(NOLOCK)	
		LEFT Join ClientTimeSheetReminderConfig CTRC WITH(NOLOCK) ON CTRC.ClientID = FCM.FinanceClientID	
		WHERE FCM.FinanceClientID = @FinanceClientID

		SELECT QBPAY.QBTPayRollTypeID,QBPAY.QBTPayRollTypeText
             FROM ClientPayrollConfig CPC WITH (NOLOCK)
			 Inner Join QBTPayRollTypeMaster QBPAY WITH (NOLOCK) ON QBPAY.QBTPayRollTypeID = CPC.QBTPayrollTypeID
			 WHERE CPC.ClientID = @FinanceClientID; 

		SET NOCOUNT OFF;

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

