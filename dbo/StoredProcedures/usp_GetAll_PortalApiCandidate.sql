

CREATE PROCEDURE [usp_GetAll_PortalApiCandidate]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 18-01-2016
-- Description	: Get Single Record of dbo.PortalApiCandidate
-- Parameters	: Exec [usp_GetAll_PortalApiCandidate]
						
-- ============================================= 
  
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		SELECT pc.PortalApiID,pc.ResumeID,pc.ResumeData,pc.CreatedDate,pc.PortalNameID 
		FROM PortalApiCandidate pc WITH(NOLOCK)
			LEFT JOIN CandidatePortal cp on cp.PortalResumeID=pc.ResumeID
		WHERE cp.CandidateID IS NULL     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

