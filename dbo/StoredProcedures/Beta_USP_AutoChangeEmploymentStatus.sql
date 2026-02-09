CREATE PROCEDURE [Beta_USP_AutoChangeEmploymentStatus]

/*
    Created By : Sandip Patel.
    Created ON : 02/19/2019
    Description :	
    
    Serving Notice Period: 
	   Once the above status is selected from dropdown by HR team and  with the new end date, The candidates who are on this status will be off boarded automatically by the system based on the new end date.
	   Contract status: Contract resignation
	   Comment : Automated system action : Status changed to - Contract resignation

    Waiting for information:
	   Once the project end date passed of the consultant, system will change the contract status from current to Waiting for information.

    Peremeters : EXEC [DBO]. [Beta_USP_AutoChangeEmploymentStatus]

*/

AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             WITH CTE
                  AS (SELECT EmploymentExpectedEndDate,
                             EmploymentOATXNID,
                             ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) RN
                      FROM EmploymentEnd EE WITH (NOLOCK)
                      WHERE EXISTS
                      (
                          SELECT 1
                          FROM EmploymentProjectStatusDetail EDP WITH (NOLOCK)
                          WHERE EDP.EmploymentOATXNID = EE.EmploymentOATXNID
                                AND EDP.EmploymentProjectStatusMasterID IN(1, 10)
                      ))
                  UPDATE EmploymentProjectStatusDetail
                    SET
                        ProjectStatusComment = CASE
                                                   WHEN x.EmploymentProjectStatusMasterID = 1
                                                   THEN ISNULL(ProjectStatusComment, '')+', Automated system action : Status changed to - Waiting for information'
                                                   WHEN X.EmploymentProjectStatusMasterID = 10
                                                   THEN ISNULL(ProjectStatusComment, '')+', Automated system action : Status changed to - Contract resignation'
                                               END,
                        EmploymentProjectStatusMasterID = CASE
                                                              WHEN x.EmploymentProjectStatusMasterID = 1
                                                              THEN 11
                                                              WHEN X.EmploymentProjectStatusMasterID = 10
                                                              THEN 6
                                                          END
                  FROM
                  (
                      SELECT CTE.EmploymentOATXNID,
                             EPS.EmploymentProjectStatusMasterID,
                             eps.ProjectStatusDtlID
                      FROM CTE
                           INNER JOIN EmploymentProjectStatusDetail EPS WITH (NOLOCK) ON CTE.EmploymentOATXNID = EPS.EmploymentOATXNID
                      WHERE CAST(EmploymentExpectedEndDate AS DATE) = CAST(GETDATE() AS DATE)
                            AND RN = 1
                  ) x
                  WHERE x.EmploymentOATXNID = EmploymentProjectStatusDetail.EmploymentOATXNID
                        AND x.ProjectStatusDtlID = EmploymentProjectStatusDetail.ProjectStatusDtlID;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

