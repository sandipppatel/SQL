

CREATE PROCEDURE [usp_IU_CandidateCRA]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 09-12-2016
-- Description	: Insert or update candidate CRA page for frointer client
/*
	
*/
-- =============================================
	@SelectionID INT = 0
	,@FileContent VARCHAR(max) = NULL	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF @SelectionID <> 0
		BEGIN
			IF exists(select * from CandidateCRA  with(nolock) where SelectionID=@SelectionID)
				BEGIN
					Update CandidateCRA set FileContent=@FileContent
					where SelectionID=@SelectionID
				END
			ELSE
				BEGIN
					INSERT INTO [dbo].CandidateCRA (
						SelectionID
						,FileContent
						)
					VALUES (
						 @SelectionID
						,@FileContent
						)
				END
				
			END			
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

