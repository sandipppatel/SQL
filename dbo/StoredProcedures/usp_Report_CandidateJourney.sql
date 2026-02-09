CREATE PROCEDURE [usp_Report_CandidateJourney]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 26th Dec 2017
-- Description	: Get Record of dbo.CandidateJourney
-- Parameters	: Exec [usp_Report_CandidateJourney] 
-- =============================================
@PageNo        INT          = 1,
@PageSize      INT          = 0,
@SelectionIDs  VARCHAR(MAX) = NULL,
@ClientID      INT          = 0,
@RequirementID INT          = 0,
@CandidateID   INT          = 0
--@CompanyID     INT          = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             --IF(@PageSize = 0)
             --    BEGIN
             --        SELECT @PageSize = COUNT(0)
             --        FROM CandidateReferral WITH (NOLOCK);
             --    END;
             IF @PageSize IS NULL
                 SET @PageSize = 20;
             DECLARE @firstRecord INT;
             SET @firstRecord = (@pageNo - 1) * @pageSize;
             SELECT S.SelectionID,
                    CM.CandidateID,
                    CM.FirstName+ISNULL(' '+CM.LastName, '') AS CandidateName,
                    CM.Email,
                    RM.RequirementID,
                    RM.RequirementCode,
                    AM.ActionName,
                    ISNULL(
                          (
                              SELECT STUFF(
                                          (
                                              SELECT --' --> '+CONVERT( VARCHAR(100), AM.ActionName)+' by '+CONVERT(VARCHAR(100), UM.DisplayUserName)+' on '+CONVERT(VARCHAR(100), SUL.ActionTakenDate)+ ISNULL(' - '+HSM.HiringStatusText,'')
                                              CASE
                                                  WHEN SUL.ActionID <> 7
                                                  THEN ' --> '+CONVERT( VARCHAR(100), AM.ActionName)+' by '+CONVERT(VARCHAR(100), UM.DisplayUserName)+' on '+CONVERT(VARCHAR(100), SUL.ActionTakenDate)+ISNULL(' - '+HSM.HiringStatusText, '')
                                                  WHEN SUL.ActionID = 7
                                                       AND ROW_NUMBER() OVER(PARTITION BY SUL.ActionID ORDER BY SUL.ActionTakenDate) = 1
                                                  THEN ' --> '+CONVERT(VARCHAR(100), AM.ActionName)+' : -->  '+ISNULL(' # '+HSM.HiringStatusText, '')+' by '+CONVERT(VARCHAR(100), UM.DisplayUserName)+' on '+CONVERT(VARCHAR(100), SUL.ActionTakenDate)
                                                  WHEN SUL.ActionID = 7
                                                       AND ROW_NUMBER() OVER(PARTITION BY SUL.ActionID ORDER BY SUL.ActionTakenDate) > 1
                                                  THEN '-->  '+ISNULL(' #      '+HSM.HiringStatusText, '')+' by '+CONVERT(VARCHAR(100), UM.DisplayUserName)+' on '+CONVERT(VARCHAR(100), SUL.ActionTakenDate)
                                              END
                                              FROM SelectionUserLogTxn SUL WITH (NOLOCK)
                                                   INNER JOIN ActionMaster AM WITH (NOLOCK) ON AM.ActionID = SUL.ActionID
                                                   INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = SUL.UserID
                                                   LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = SUL.HiringStatusID
                                              WHERE SUL.SelectionID = S.SelectionID
                                              ORDER BY SUL.ActionTakenDate
                                              FOR XML PATH(''), TYPE
                                          ).value('.', 'VARCHAR(MAX)'), 1, 1, SPACE(0))
                          ),
                          (
                              SELECT STUFF(
                                          (
                                              SELECT --' --> '+CONVERT( VARCHAR(100), AM.ActionName)+' by '+CONVERT(VARCHAR(100), UM.DisplayUserName)+' on '+CONVERT(VARCHAR(100), MS.ActionTakenDate) + ISNULL(' - '+HSM.HiringStatusText,'')
                                              CASE
                                                  WHEN MS.ActionTaken <> 7
                                                  THEN ' --> '+CONVERT( VARCHAR(100), AM.ActionName)+' by '+CONVERT(VARCHAR(100), UM.DisplayUserName)+' on '+CONVERT(VARCHAR(100), MS.ActionTakenDate)+ISNULL(' - '+HSM.HiringStatusText, '')
                                                  WHEN MS.ActionTaken = 7
                                                       AND ROW_NUMBER() OVER(PARTITION BY MS.ActionTaken ORDER BY MS.ActionTakenDate) = 1
                                                  THEN ' --> '+CONVERT(VARCHAR(100), AM.ActionName)+' : -->  '+ISNULL(' # '+HSM.HiringStatusText, '')+' by '+CONVERT(VARCHAR(100), UM.DisplayUserName)+' on '+CONVERT(VARCHAR(100), MS.ActionTakenDate)
                                                  WHEN ms.ActionTaken = 7
                                                       AND ROW_NUMBER() OVER(PARTITION BY MS.ActionTaken ORDER BY MS.ActionTakenDate) > 1
                                                  THEN '-->  '+ISNULL(' #      '+HSM.HiringStatusText, '')+' by '+CONVERT(VARCHAR(100), UM.DisplayUserName)+' on '+CONVERT(VARCHAR(100), MS.ActionTakenDate)
                                              END
                                              FROM MultipleSelection MS WITH (NOLOCK)
                                                   INNER JOIN ActionMaster AM WITH (NOLOCK) ON AM.ActionID = MS.ActionTaken
                                                   INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = MS.UserID
                                                   LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                                                   LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                                                   LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                                              WHERE MS.SelectionID = S.SelectionID
                                              ORDER BY MS.ActionTakenDate DESC
                                              FOR XML PATH(''), TYPE
                                          ).value('.', 'VARCHAR(MAX)'), 1, 1, SPACE(0))
                          )) AS ActionLog
             FROM Selection S
                  INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
                  INNER JOIN ActionMaster AM WITH (NOLOCK) ON AM.ActionID = SS.ActionID
             WHERE S.SelectionID IN
             (
                 SELECT SelectionID
                 FROM Selection S WITH (NOLOCK)
                      INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
                 WHERE((@ClientId <> 0
                        AND RM.ClientID = @ClientId)
                       OR (@ClientId = 0
                           AND 1 = 1))
                      AND ((@RequirementID <> 0
                            AND RM.RequirementID = @RequirementID)
                           OR (@RequirementID = 0
                               AND 1 = 1))
                      AND ((@CandidateID <> 0
                            AND S.CandidateID = @CandidateID)
                           OR (@CandidateID = 0
                               AND 1 = 1))
             )
             ORDER BY CM.CandidateID;
             --OFFSET @firstRecord ROWS FETCH NEXT @pageSize ROWS ONLY
             --OPTION(RECOMPILE);
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling                  
         END CATCH;
     END;

GO

