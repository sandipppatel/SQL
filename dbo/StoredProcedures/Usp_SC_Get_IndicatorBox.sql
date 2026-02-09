
CREATE PROCEDURE [Usp_SC_Get_IndicatorBox]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 13-05-2022
-- Description:	Get Indicator Box
-- EXEC Usp_SC_Get_IndicatorBox 0
-- =============================================
@ClientID AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY 

	IF NOT EXISTS (SELECT TOP 1 1 FROM IndicatorBoxMaster WITH(NOLOCK) WHERE ClientID = @ClientID)
	BEGIN
		SET @ClientID = 0;
	END;

	SELECT TOP 1
		IBM.IndicatorBoxMasterID,
		IBM.ClientID,
		IBM.ViewScoreSection,
		IBM.ContactAccessibilitySection,
		IBM.ScoreBreakdownSection,
		IBM.VideoSection,
		IBM.LearnMoreSection,
		IBM.Layout,
		IBM.InternalStyle,
		IBM.InternalScript,
		IBM.EnablePostToSourceAbled,
		IBM.IsActive,
		IBM.CreatedDate,
		IBM.CreatedBy,
		IBM.UpdatedDate,
		IBM.UpdatedBy 
	FROM IndicatorBoxMaster IBM WITH(NOLOCK)
		WHERE IBM.ClientID = @ClientID
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

