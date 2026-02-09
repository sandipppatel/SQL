CREATE PROCEDURE [Beta_usp_GetAll_Employment_Extension]
-- =============================================
-- Author		: Sweta Rana
-- Create date	: 18 april 2023
-- Description	: Get the Employee Extension
--Parameters	: Exec [Beta_usp_GetAll_Employment_Extensions] @EmploymentOATXNID=2621,@CompanyID=1	
-- =============================================
	@EmploymentOATXNID INT = 0,
	@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
			SELECT EmploymentExtensionID
			  ,EmploymentOATxnID as EmploymentOATXNID
			  ,ExtensionReceivedDate = CONVERT(VARCHAR(15),EED.ExtensionReceivedDate,101) 
			  ,ExtensionStartDate=CONVERT(VARCHAR(15),EED.ExtensionStartDate,101) 
			  ,ExtensionEndDate=CONVERT(VARCHAR(15),EED.ExtensionEndDate,101)
			  ,NewBillRate
			  ,ExtensionNewBillRateTypeID=NewBillRateTypeID
			  ,BillRateTypeText=ISNULL(CPTM.PayRateTypeText,'')
			  ,NewPayRate
			  ,PayRateTypeID=NewPayRateTypeID
			  ,PayRateTypeText=ISNULL(OPTM.PayRateTypeText,'')
			  ,HikePercentage
			  ,Notes
			  ,UserID=CreatedOrModifiedBy
			  ,CreatedOrModifiedDate = CONVERT(VARCHAR(15),EED.CreatedOrModifiedDate,101) 
			FROM [dbo].[EmploymentExtensionDetails] EED						
			LEFT JOIN PayRateTypeMaster CPTM WITH(NOLOCK) ON CPTM.PayRateTypeID=EED.NewBillRateTypeID
			LEFT JOIN PayRateTypeMaster OPTM WITH(NOLOCK) ON OPTM.PayRateTypeID=EED.NewPayRateTypeID
			
			WHERE EED.EmploymentOATXNID=@EmploymentOATXNID
				AND EED.CompanyID=@CompanyID

		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

