
CREATE PROCEDURE [Usp_SC_Get_TermsAndCondsFileVersion]
	-- =============================================
	-- Author: Shailesh Desai
	-- Create date	: 08-06-2021
	-- Description	: TermsAndCondsFileVersion
	--Parameters	: Exec Usp_SC_Get_TermsAndCondsFileVersion
	-- =============================================
	@CompanyID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF(@CompanyID <> 0)
			BEGIN
				IF(EXISTS(SELECT 1 FROM CompanyAgreementFile WITH (NOLOCK) WHERE CompanyID = @CompanyID))
					BEGIN							
						SELECT TOP 1 TV.TermsAndCondsFileVersionID,TV.FilePath 
						FROM TermsAndCondsFileVersion TV WITH (NOLOCK)
						INNER JOIN CompanyAgreementFile CF WITH(NOLOCK) 
								ON CF.TermsAndCondsFileVersionID = TV.TermsAndCondsFileVersionID
						WHERE CompanyID = @CompanyID
					END
				ELSE
					BEGIN
						SELECT TOP 1 TV.TermsAndCondsFileVersionID,TV.FilePath
						FROM TermsAndCondsFileVersion TV WITH (NOLOCK)
						ORDER BY TermsAndCondsFileVersionID ASC
					END
			END
		ELSE
			BEGIN
				SELECT TOP 1 TermsAndCondsFileVersionID,FilePath
				FROM TermsAndCondsFileVersion  WITH (NOLOCK)
				ORDER BY TermsAndCondsFileVersionID DESC
			END
		
		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

