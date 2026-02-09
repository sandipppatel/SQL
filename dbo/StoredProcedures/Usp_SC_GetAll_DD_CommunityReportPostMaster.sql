
CREATE PROCEDURE [Usp_SC_GetAll_DD_CommunityReportPostMaster]
-- =============================================
-- Author		: Suchit Khunt
-- Create date	: 10-01-2022
-- Description	: Get All Record of dbo.CommunityReportPostMaster
--Parameters	: Exec Usp_SC_GetAll_DD_CommunityReportPostMaster
-- ============================================= 
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT CAST(CommunityReportPostID AS NVARCHAR(MAX)) AS value
			,ReportPostName AS text
		FROM CommunityReportPostMaster WITH (NOLOCK);
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

