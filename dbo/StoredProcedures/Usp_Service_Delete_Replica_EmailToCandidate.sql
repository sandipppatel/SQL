CREATE PROCEDURE [Usp_Service_Delete_Replica_EmailToCandidate]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 11-02-2016
	-- Description	: DEL Replica_EmailToCandidate AFTER SEND MAIL SUCCESS
	--Parameters	: Exec [Usp_Delete_Replica_EmailToCandidate] 2
	-- =============================================
	@EmailToCandidateID INT = 0
AS
BEGIN
	BEGIN TRY
			DELETE FROM Replica_EmailToCandidate WHERE EmailToCandidateID=@EmailToCandidateID				
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

