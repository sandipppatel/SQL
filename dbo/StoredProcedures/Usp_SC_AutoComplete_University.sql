
CREATE PROCEDURE [Usp_SC_AutoComplete_University]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 28-10-2022
-- Description:	Get all university for auto-complete
-- EXEC Usp_SC_AutoComplete_University 'L'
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
		 AND CompanyTypeID = 2
		 ORDER BY CompanyName
		 OPTION (RECOMPILE);
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

