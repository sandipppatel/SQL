

CREATE PROCEDURE [Usp_I_AssignJobstoUsersBySetting]
-- =============================================
-- Author:		Nevish Jariwala
-- Create date:	07/04/2020
-- Description:	Assign user to jobs by UserNotificationSetting
-- Exec Usp_I_AssignJobstoUsersBySetting 1,622,2
-- =============================================
@AssignJobsTypeMasterID INT = 1,
@UserID                 INT = 0,
@CompanyID              INT = 1
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF OBJECT_ID('tmpdb..#TempRequirementlist') IS NOT NULL
                 BEGIN
                     DROP TABLE #TempRequirementlist;
                 END;
             SELECT RM.RequirementID,
                    ROW_NUMBER() OVER(ORDER BY RM.RequirementID) SrNo
             INTO #TempRequirementlist
             FROM RequirementMaster RM WITH (NOLOCK)
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
             WHERE RST.StatusID in (1,10,14)
                   AND (EXISTS
                       (
                           SELECT 1
                           FROM [dbo].UserMaster UM1 WITH (NOLOCK)
                                INNER JOIN [dbo].[vw_AddressDetail] RA WITH (NOLOCK) ON UM1.StateID = RA.StateID
                                INNER JOIN [dbo].requirementLocation RL WITH (NOLOCK) ON RA.AddressID = RL.AddressID
                           WHERE RL.RequirementID = RM.RequirementID
                                 AND UM1.UserID = @UserID
                       )
                           OR (@AssignJobsTypeMasterID = 1
                               AND 1 = 1))
                        AND NOT EXISTS
             (
                 SELECT 1
                 FROM RequirementAssignTxn RAT WITH (NOLOCK)
                 WHERE RAT.RequirementID = RM.RequirementID
                       AND RAT.UserID = @UserID
             );
             INSERT INTO RequirementAssignTxn
             (RequirementID,
              UserID,
              IsRequirementAssignedActive,
              PriorityID,
              RequirementAssignDate,
              CreatedBy,
              CreatedDate,
              CompanyID
             )
                    SELECT RequirementID,
                           @UserID,
                           1,
                           2,
                           GETDATE(),
                           1,
                           GETDATE(),
                           @CompanyID
                    FROM #TempRequirementlist WITH (nolock);
                     DROP TABLE #TempRequirementlist;

         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

