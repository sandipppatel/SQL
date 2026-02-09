

CREATE PROCEDURE [Beta_usp_Get_ClientMarkup]
	-- =============================================
	-- Author: SWETA RANA
	-- Create date	: 8/1/2019
	-- Description	: Markup for Indiviual MarkupID
	--Parameters	: Exec [Beta_usp_Get_ClientMarkup] 1,5
	-- =============================================
	@CompanyID TINYINT=NULL,
	@MarkupID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT MarkupTypeID,
		ConditionID,
		MarkupAppliedOnID as MarkupAppliedOn,
		BillRateMin,
		BillRateMax,
		MarkupAmount,
		ClientID,
		MarkupID,
		JTM.JobTitleText,
		IsActive
		FROM ClientMarkupMaster CMM WITH (NOLOCK)
		LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) ON (JTM.JobTitleID = CMM.MarkupAppliedOnID AND CMM.MarkupTypeID=2)
		WHERE MarkupID=@MarkupID 
		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

