CREATE PROCEDURE[dbo].[Beta_usp_U_PortalApiCandidate]
(
	@ResumeID VARCHAR(50)	
)
AS
BEGIN
	BEGIN TRY
		UPDATE PortalApiCandidate SET IsCreated=1 WHERE ResumeID=@ResumeID	     
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

