
--Auther : Haresh Kyada
--Date	 : 16-06-2017
-- insert api call xml 
CREATE PROCEDURE[dbo].[usp_IU_PortalApiCandidate]
(
	@ResumeID VARCHAR(50),
	@ResumeData VARCHAR(MAX) =NULL,
	@PortalNameID INT =NULL
)
AS
BEGIN
	BEGIN TRY
		INSERT INTO PortalApiCandidate
           (
		    [ResumeID]
			,[ResumeData]
			 ,[CreatedDate]
		    ,[PortalNameID])	
     VALUES
           (
		   @ResumeID
		   ,@ResumeData
		   ,GETDATE()
		   ,@PortalNameID)           
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

