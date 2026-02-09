

CREATE PROCEDURE [USP_SC_App_JobSeeker_RequirementStatus] 

/*
Author		: Toseef Khilji
Updated On	: 19 Dec 2023
Description	: View the Candidate status on applied job to specific Requirement.
Parameters	: Exec [USP_SC_App_JobSeeker_RequirementStatus] 9045, 13963
*/

@RequirementID INT = NULL,
@CandidateID   INT = NULL
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;
        DECLARE @CompanyID INT = 0
    
        IF EXISTS
        (
            SELECT 1
            FROM Selection S WITH (NOLOCK)
            WHERE CandidateID = @CandidateID
                  AND RequirementID = @RequirementID
        )
        BEGIN
            WITH StatusCTE AS (
                SELECT
                    ROW_NUMBER() OVER (ORDER BY am1.ActionID) StatusID,
                    am1.ActionID AS ActionID,
                    CASE 
                        WHEN am1.ActionID = 2 THEN 'Applied'
                        WHEN am1.ActionID IN (3, 4) THEN 'In Review'
                        WHEN am1.ActionID = 5 THEN 'Interview'
                        WHEN am1.ActionID IN (6, 7) THEN 'Hired' 
                        WHEN am1.ActionID = 8 THEN 'Not Selected'
                        ELSE ''
                    END AS ActionName,
                    x.ActionTakenDate,
                    x.CurrentActionID
                FROM ActionMaster AM1 WITH (NOLOCK)
                LEFT JOIN
                (
                    SELECT 
                        MS.SelectionID, 
                        Ms.ActionTaken,
                        Ms.ActionTakenDate, 
                        SS.ActionID AS CurrentActionID, 
                        JTM.JobTitleText, 
                        OAM.HiringStatusID, 
                        MS.MultipleSelectionID, 
                        RM.ClientID
                    FROM MultipleSelection MS WITH (NOLOCK)
                        INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                        INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
                        INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = s.RequirementID
                        INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
                        LEFT JOIN OfferAcceptedTXN OAT  WITH(NOLOCK) ON OAT.MultipleSelectionID = Ms.MultipleSelectionID
                        LEFT JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                    WHERE CandidateID = @CandidateID
                        AND s.RequirementID = @RequirementID 
                        AND ms.ActionTaken <= ss.ActionID
                ) x ON x.ActionTaken = am1.ActionID
                WHERE ((@CompanyID IN (0, 1) AND AM1.ActionID IN (2, 3, 4, 5, 6, 7, 8))
                    OR 
                    (@CompanyID NOT IN (0, 1) AND AM1.ActionID IN (3, 4, 5, 6, 7, 8)))
            )
            
            SELECT
                StatusID,
                MAX(ActionID) AS ActionID,
                MAX(ActionName) AS ActionName,
                ActionTakenDate,
                CASE
                    WHEN MAX(ActionID) < MAX(CurrentActionID) THEN 'Completed'
                    WHEN MAX(ActionID) = MAX(CurrentActionID) THEN 'Current Active'
                END AS ActionStatus
            FROM StatusCTE
            WHERE ActionName NOT IN ('Hired', 'Not Selected') OR StatusID = (SELECT MIN(StatusID) FROM StatusCTE WITH (NOLOCK) WHERE ActionName IN ('Hired', 'Not Selected'))
            GROUP BY StatusID, ActionTakenDate
            ORDER BY StatusID;
        END;
        ELSE
        BEGIN
            SELECT *
            FROM dbo.UDF_GetSPStatusAndMessage(0, 207);
            RETURN;
        END;
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
        SELECT *
        FROM dbo.UDF_GetSPStatusAndMessage(0, 207);
    END CATCH;
END;

GO

