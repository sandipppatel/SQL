

CREATE PROCEDURE [Usp_Report_PortalProfileCount]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 16-03-2018
	-- Description	: Get summary of candidate count for Portal. 
	-- Parameters	: Exec [Usp_Report_PortalProfileCount]  21
	-- =============================================
	@PortalNameID INT = 0
	,@StartDate Datetime = NULL -- '2017-03-01', 
	,@EndDate Datetime = NULL -- '2017-03-29'
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
	
		IF @StartDate IS NULL
			BEGIN
				SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))
			END
		IF @EndDate IS NULL
			BEGIN
				SET @EndDate = GETDATE()
			END;

		IF(@PortalNameID IS NULL)
			BEGIN
				SET @PortalNameID=0
			END
		
		;WITH tmp AS (
			SELECT PortalNameID,COUNT(0) AS ProfileCount FROM CandidatePortal WITH(NOLOCK)
				WHERE PortalNameID IS NOT NULL
					--AND CreatedBy IS NOT NULL
					AND CAST( CreatedDate AS DATE)
						BETWEEN CAST(@StartDate AS DATE)
							AND CAST(@EndDate AS DATE)
					AND ((@PortalNameID>0 AND PortalNameID=@PortalNameID)OR (@PortalNameID=0 and 1=1))
				GROUP BY PortalNameID
			)
		
		SELECT pm.PortalNameID,pm.PortalNameText,isnull(tt.ProfileCount,0) as ProfileCount
			,COUNT(0) Over() as  TotalCount 
			FROM PortalNameMaster pm WITH(NOLOCK)
				LEFT JOIN tmp tt 
					ON tt.PortalNameID=pm.PortalNameID
			WHERE ((@PortalNameID>0 AND pm.PortalNameID=@PortalNameID)OR (@PortalNameID=0 and 1=1))
			ORDER BY PortalNameText ASC

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END;

GO

