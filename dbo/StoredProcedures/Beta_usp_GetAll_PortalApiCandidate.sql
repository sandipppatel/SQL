


CREATE PROCEDURE [Beta_usp_GetAll_PortalApiCandidate]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 15-10-2018
-- Description	: Get Single Record of dbo.PortalApiCandidate
-- Parameters	: Exec [Beta_usp_GetAll_PortalApiCandidate]
						
-- ============================================= 
@PageNo INT = 1
,@PageSize INT = 0  
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = 20
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize
		SELECT  pc.PortalApiID,pc.ResumeID,pc.ResumeData,pc.CreatedDate,pc.PortalNameID 
		FROM PortalApiCandidate pc WITH(NOLOCK)
			LEFT JOIN CandidatePortal cp on cp.PortalResumeID=pc.ResumeID
			WHERE cp.CandidateID IS NULL  and IsCreated = 0
		ORDER BY PC.PortalApiID DESC 
		Offset @firstRecord ROWS 
		FETCH NEXT @pageSize ROWS ONLY
		OPTION (RECOMPILE);
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

