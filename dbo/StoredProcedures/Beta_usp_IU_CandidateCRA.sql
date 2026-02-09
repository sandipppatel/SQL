

CREATE PROCEDURE [Beta_usp_IU_CandidateCRA]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 11/13/2018
-- Description	: Insert or update candidate CRA page for frointer client
/*
	
*/
-- =============================================
@CompanyID TINYINT=0
,@SelectionID INT = 0
,@FileContent VARCHAR(max) = NULL	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF @SelectionID <> 0
			BEGIN
				IF EXISTS(SELECT * FROM CandidateCRA  WITH(NOLOCK) WHERE SelectionID=@SelectionID)
					BEGIN
						Update CandidateCRA set FileContent=@FileContent
						where SelectionID=@SelectionID AND CompanyID=@CompanyID
					END
				ELSE
					BEGIN
						INSERT INTO [dbo].CandidateCRA (
							SelectionID
							,FileContent
							,CompanyID
							)
						VALUES (
							 @SelectionID
							,@FileContent
							,@CompanyID
							)
					END				
			END			
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

