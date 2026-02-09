
CREATE PROCEDURE [Usp_AI_Get_PortalHireCount] 
-- =============================================
-- Author: Jeevanshu Dua
-- Create date: 2/9/2023
-- Description: Get Hire count from the portals.
-- Parameters: Exec [Usp_AI_Get_PortalHireCount] 
-- =============================================
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;


		SELECT CP.PortalName,Count (VH.CandidateID) As Cnt_Candidate
		FROM VW_Hired VH WITH (NOLOCK)
		INNER JOIN CandidatePortal CP WITH (NOLOCK)ON CP.CandidateID=VH.CandidateID
		WHERE CP.PortalName IS NOT NULL AND CP.PortalName <>''
		Group By CP.PortalName
		ORDER BY Cnt_Candidate DESC

    
		SET NOCOUNT OFF;


	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

