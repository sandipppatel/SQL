CREATE PROCEDURE [Beta_usp_Get_ClubMaster]
	-- =============================================
	-- Author :HARESH KYADA 
	-- Create date	: 03/02/2021
	-- Description	: get for individual ClubMaster
	-- =============================================
	@CompanyID tinyint=1
	,@ClubID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ClubID
				,ClubName
				,CompanyID
		FROM ClubMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 ClubID = @ClubID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

