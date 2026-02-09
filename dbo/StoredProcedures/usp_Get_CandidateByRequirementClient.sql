CREATE PROCEDURE [usp_Get_CandidateByRequirementClient]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 26th Dec 2017
-- Description	: Get All Record of Requirement By Client
--Parameters	: Exec [usp_Get_CandidateByRequirementClient] 
-- =============================================
@ClientID      INT     = 0,
@RequirementID INT     = 0 --,
--@CompanyID     TINYINT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),EMAIL)AS CandidateName,			 
                    CM.Email,
                    RM.RequirementID,
                    RM.ClientID,
				CM.CandidateID
             FROM CandidateMaster CM WITH (NOLOCK)
                  INNER JOIN Selection S WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
             WHERE((@ClientId <> 0
                    AND RM.ClientID = @ClientId)
                   OR (@ClientId = 0
                       AND 1 = 1))
                  AND ((@RequirementID <> 0
                        AND RM.RequirementID = @RequirementID)
                       OR (@RequirementID = 0
                           AND 1 = 1))
             ORDER BY CM.FirstName;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling                  
         END CATCH;
     END;

GO

