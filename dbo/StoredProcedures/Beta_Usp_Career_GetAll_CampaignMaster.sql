CREATE PROCEDURE [Beta_Usp_Career_GetAll_CampaignMaster]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 11th June 2020
-- Description	: Get All Record of dbo.CampaignMaster
--Parameters	: Exec [Beta_Usp_Career_GetAll_CampaignMaster] 1,10,null,null,4
-- =============================================

@PageNo           INT      = 1,
@PageSize         INT      = 10,
@StartDate        DATETIME = NULL,
@EndDate          DATETIME = NULL,
@CampaignStatusID TINYINT  = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @FirstRec INT;
             SELECT @FirstRec = (@PageNo - 1) * @PageSize;
			 DECLARE @recordCount INT = 0;
             WITH CTE
                  AS (SELECT CM.CampaignID,
                             CM.CampaignName,
                             CM.CampaignSubject,
                             CM.SenderID,
                             --CM.CampaignStatusID,
                             CM.IsActive,
                             CASE
                                 WHEN CM.IsActive = 1
                                 THEN 'Active'
                                 WHEN CM.IsActive = 0
                                 THEN 'Inactive'
                             END CampaignIsActiveStatus,
                             -- CSM.CampaignStatusName,
                             COUNT(0) OVER() AS TotalCount,
                             X.DisplayUserName AS CreatedOrModifiedByName,
                             X.ModifiedDate AS CreatedOrModifiedDate,
                             X.CampaignStatusID,
                             CSM.CampaignStatusName,
					    CM.CampaignBody,
						(
					SELECT COUNT(1) 
					FROM CampaignContactListTxn WITH (NOLOCK) 
					WHERE CampaignID = CM.CampaignID AND IsActive = 1
					) AS ContactListCount
                      --(0) AS TotalCampaigns,
                      --(0) AS DraftCampaignCount,
                      --(0) AS SceduleCampaignCount,
                      --(0) AS RunningCampaignCount,
                      --(0) AS CompletedCampaignCount
                      FROM CampaignMaster CM WITH (NOLOCK)
                           OUTER APPLY
                      (
                          SELECT TOP (1) UM.DisplayUserName,
                                         CAL.ModifiedDate,
                                         CAL.ModifiedBy,
                                         CAL.CampaignID,
                                         CampaignStatusID
                          FROM CampaignActivityLog CAL WITH (NOLOCK)
                               INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = CAL.ModifiedBy
                          WHERE CAL.CampaignID = CM.CampaignID
                          ORDER BY CAL.ModifiedDate DESC
                      ) X INNER JOIN CampaignStatusMaster CSM WITH (NOLOCK) ON CSM.CampaignStatusID = X.CampaignStatusID
                      WHERE(((@StartDate IS NOT NULL
                              AND CAST(x.ModifiedDate AS DATE) >= CAST(@StartDate AS DATE))
                             OR (@StartDate IS NULL
                                 AND 1 = 1))
                            AND ((@EndDate IS NOT NULL
                                  AND CAST(x.ModifiedDate AS DATE) <= CAST(@EndDate AS DATE))
                                 OR (@EndDate IS NULL
                                     AND 1 = 1))))

                  SELECT CampaignID,
                         CampaignName,
                         CampaignSubject,
                         SenderID,
                         IsActive,
                         CampaignIsActiveStatus,
                         TotalCount,
                         CreatedOrModifiedByName,
                         CreatedOrModifiedDate,
                         CampaignStatusID,
                         CampaignStatusName,
						 CampaignBody,
						 ContactListCount,
					(SELECT COUNT(1) FROM CampaignContactListTxn CCLT WITH (NOLOCK) WHERE CCLT.CampaignID = CampaignID) AS ContactListCount,
                  (
                      SELECT COUNT(1)
                      FROM CTE
                  ) AS TotalCampaigns,
                  (
                      SELECT COUNT(1)
                      FROM CTE
                      WHERE CampaignStatusID = 1
                            AND IsActive = 1
                  ) AS DraftCampaignCount,
                  (
                      SELECT COUNT(1)
                      FROM CTE
                      WHERE CampaignStatusID = 2
                            AND IsActive = 1
                  ) AS SceduleCampaignCount,
                  (
                      SELECT COUNT(1)
                      FROM CTE
                      WHERE CampaignStatusID = 3
                            AND IsActive = 1
                  ) AS RunningCampaignCount,
                  (
                      SELECT COUNT(1)
                      FROM CTE
                      WHERE CampaignStatusID = 4
                            AND IsActive = 1
                  ) AS CompletedCampaignCount
                  FROM CTE
                  WHERE((@CampaignStatusID > 0
                         AND CampaignStatusID = @CampaignStatusID
                         AND IsActive = 1)
                        OR (@CampaignStatusID = 0
                            AND 1 = 1))
							AND EXISTS (SELECT CampaignID FROM CTE WHERE((@CampaignStatusID > 0
                         AND CampaignStatusID = @CampaignStatusID
                         AND IsActive = 1)
                        OR (@CampaignStatusID = 0
                            AND 1 = 1)))
							UNION ALL
SELECT 0,
                         '',
                         '',
                         0,
                         1,
                         '1',
                         0,
                         '',
                         '',
                         @CampaignStatusID,
                         '',
						 '',
						 0,
					0,
                  (
                      SELECT COUNT(1)
                      FROM CTE
                  ) AS TotalCampaigns,
                  (
                      SELECT COUNT(1)
                      FROM CTE
                      WHERE CampaignStatusID = 1
                            AND IsActive = 1
                  ) AS DraftCampaignCount,
                  (
                      SELECT COUNT(1)
                      FROM CTE
                      WHERE CampaignStatusID = 2
                            AND IsActive = 1
                  ) AS SceduleCampaignCount,
                  (
                      SELECT COUNT(1)
                      FROM CTE
                      WHERE CampaignStatusID = 3
                            AND IsActive = 1
                  ) AS RunningCampaignCount,
                  (
                      SELECT COUNT(1)
                      FROM CTE
                      WHERE CampaignStatusID = 4
                            AND IsActive = 1
                  ) AS CompletedCampaignCount WHERE NOT EXISTS (SELECT CampaignID FROM CTE WHERE((@CampaignStatusID > 0
                         AND CampaignStatusID = @CampaignStatusID
                         AND IsActive = 1)
                        OR (@CampaignStatusID = 0
                            AND 1 = 1)))
                  ORDER BY CreatedOrModifiedDate DESC
                  OFFSET @FirstRec ROWS FETCH NEXT @pageSize ROWS ONLY
                  OPTION(RECOMPILE);
             
/*SELECT CM.CampaignID,
                    CM.CampaignName,
                    CM.CampaignSubject,
                    CM.SenderID,
                    --CM.CampaignStatusID,
                    CM.IsActive,
                    CASE
                        WHEN CM.IsActive = 1
                        THEN 'Active'
                        WHEN CM.IsActive = 0
                        THEN 'InActive'
                    END CampaignIsActiveStatus,
                    -- CSM.CampaignStatusName,
                    COUNT(0) OVER() AS TotalCount,
                    X.DisplayUserName AS CreatedOrModifiedByName,
                    X.ModifiedDate AS CreatedOrModifiedDate,
                    X.CampaignStatusID,
                    CSM.CampaignStatusName
             --(0) AS TotalCampaigns,
             --(0) AS DraftCampaignCount,
             --(0) AS SceduleCampaignCount,
             --(0) AS RunningCampaignCount,
             --(0) AS CompletedCampaignCount
             FROM CampaignMaster CM WITH (NOLOCK)
                  OUTER APPLY
             (
                 SELECT TOP (1) UM.DisplayUserName,
                                ModifiedDate,
                                CAL.ModifiedBy,
                                CAL.CampaignID,
                                CampaignStatusID
                 FROM CampaignActivityLog CAL WITH (NOLOCK)
                      INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = CAL.ModifiedBy
                 WHERE CAL.CampaignID = CM.CampaignID
                 ORDER BY CAL.ModifiedDate DESC
             ) X INNER JOIN CampaignStatusMaster CSM WITH (NOLOCK) ON CSM.CampaignStatusID = X.CampaignStatusID
             WHERE(((@StartDate IS NOT NULL
                     AND CAST(x.ModifiedDate AS DATE) >= CAST(@StartDate AS DATE))
                    OR (@StartDate IS NULL
                        AND 1 = 1))
                   AND ((@EndDate IS NOT NULL
                         AND CAST(x.ModifiedDate AS DATE) <= CAST(@EndDate AS DATE))
                        OR (@EndDate IS NULL
                            AND 1 = 1)))
                  AND ((@CampaignStatusID > 0
                        AND x.CampaignStatusID = @CampaignStatusID
                        AND CM.IsActive = 1)
                       OR (@CampaignStatusID = 0
                           AND 1 = 1))
             ORDER BY CampaignID ASC
             OFFSET @FirstRec ROWS FETCH NEXT @pageSize ROWS ONLY
             OPTION(RECOMPILE);*/

         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

