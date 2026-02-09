
CREATE PROCEDURE [Usp_SC_AutoComplete_SupportProvider]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 28-10-2022
-- Description:	Get all support provider for auto-complete
-- EXEC Usp_SC_AutoComplete_SupportProvider 'L'
-- =============================================
	@SearchTerms varchar(500)=NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		 SELECT CAST(CompanyID AS nvarchar(20)) AS value,
		 CompanyName AS text
		 FROM CompanyMaster WITH(NOLOCK)
		 WHERE CompanyName like @SearchTerms+'%'
		 AND CompanyTypeID = 1
		 ORDER BY CompanyName
		 OPTION (RECOMPILE);
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

