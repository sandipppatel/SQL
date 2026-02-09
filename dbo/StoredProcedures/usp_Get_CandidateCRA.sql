

CREATE PROCEDURE [usp_Get_CandidateCRA]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 09-12-2016
-- Description	: Get candidate CRA page for frointer client
/*
	
*/
-- =============================================
	@SelectionID INT = 0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		
		select SelectionID,FileContent from CandidateCRA  with(nolock) where SelectionID=@SelectionID
			
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

