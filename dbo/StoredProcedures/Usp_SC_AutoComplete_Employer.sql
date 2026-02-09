
CREATE PROCEDURE [Usp_SC_AutoComplete_Employer]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 06-10-2022
-- Description:	Get all employer for auto-complete
-- EXEC Usp_SC_AutoComplete_Employer 'LLC'
-- =============================================
	@SearchTerms varchar(500)=NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		 SELECT CAST(ClientID AS nvarchar(20)) AS value,
		 ClientName AS text
		 FROM ClientMaster WITH(NOLOCK)
		 WHERE ClientName like @SearchTerms+'%'
		 ORDER BY ClientName
		 OPTION (RECOMPILE);
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

