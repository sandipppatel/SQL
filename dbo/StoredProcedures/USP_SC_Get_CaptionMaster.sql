
CREATE PROCEDURE [USP_SC_Get_CaptionMaster]
-- =============================================
-- Author:		Sunil Patel
-- Create date: 5th April 2022
-- Description: Get caption of zipcode
-- EXEC USP_SC_Get_CaptionMaster 1
-- =============================================
-- Add the parameters for the stored procedure here
@CountryId AS INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;		
		SELECT
			CM.CaptionType		   
		   ,CM.CaptionText		   
		FROM CaptionMaster CM WITH (NOLOCK)
		WHERE CM.CountryID = @CountryId		
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
END;

GO

