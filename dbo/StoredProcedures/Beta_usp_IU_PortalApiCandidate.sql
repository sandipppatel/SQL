CREATE PROCEDURE [Beta_usp_IU_PortalApiCandidate]
(
	@ResumeID VARCHAR(50)
	,@ResumeData VARCHAR(MAX) =NULL
	,@PortalNameID INT =NULL
	,@CompanyID TINYINT =NULL
)
AS
BEGIN
	BEGIN TRY
		INSERT INTO PortalApiCandidate
           (
		    [ResumeID]
			,[ResumeData]
			,[CreatedDate]
		    ,[PortalNameID]
			,CompanyID)	
     VALUES
           (
		   @ResumeID
		   ,@ResumeData
		   ,GETDATE()
		   ,@PortalNameID
		   ,@CompanyID)           
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

