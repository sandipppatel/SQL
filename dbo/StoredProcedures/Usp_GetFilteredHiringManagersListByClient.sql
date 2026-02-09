
CREATE PROCEDURE [dbo].[Usp_GetFilteredHiringManagersListByClient]
/*
Author		: Brijesh
Created On	: 12-March-2024
Description	: Returns all hiring managers with completed trainings
Srno.       UpdatedBy						UpdateOn					Comments
1.			Brijesh							02-May-2024					Changed not exists condition to exists in where subquery
2.			Brijesh							23-May-2024					resolved filter issue 
*/
	@SearchString VARCHAR(150) = NULL,
	@DTHMBulkUpload DTClientHiringManagerBulkUpload READONLY,
	@ClientID int = 0
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		;WITH CTE_Training AS (
    SELECT 
        chm.FirstName,
        chm.LastName,
        chm.Site,
        chm.Division,
        chm.Email,
        CASE
            WHEN chm.Training LIKE '%I & U%' OR chm.Training LIKE '%I&U%' OR chm.Training LIKE '%I AND U%' OR chm.Training LIKE '%DISABILITY INSIGHTS AND UNDERSTANDINGS%'
                THEN 'I & U'
				WHEN lower(chm.Training) LIKE lower('%interview%')
                THEN 'Interview'
            ELSE chm.Training
        END AS Training,
        chm.TrainingDate
    FROM @DTHMBulkUpload chm
)
SELECT 
    cte.FirstName,
    cte.LastName,
    cte.Site,
    cte.Division,
    cte.Email,
    cte.Training,
    cte.TrainingDate
FROM CTE_Training cte
WHERE NOT EXISTS(
    SELECT 1 
    FROM VW_GetAllHiringManagers VW WITH(NOLOCK) 
    WHERE ClientID = @ClientID 
      AND RTRIM(LTRIM(vw.Email)) = RTRIM(LTRIM(cte.Email))
      AND EXISTS (
          SELECT 1
          FROM STRING_SPLIT(vw.CompletedTrainingData, ',') s1
          WHERE RTRIM(LTRIM(s1.value)) = RTRIM(LTRIM(cte.Training))
      )
)


		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

