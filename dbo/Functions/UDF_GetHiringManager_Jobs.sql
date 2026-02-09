CREATE FUNCTION [dbo].[UDF_GetHiringManager_Jobs](
-- =============================================
-- Author:		Vaibhavi Raval
-- Create date:	15 Dec 2020
-- Description:	To get hiring manager's jobs
-- =============================================
-- Add the parameters for the function here
@UserID INT = 0)
RETURNS @RequirementIDs TABLE
(
-- Add the column definitions for the TABLE variable here
RID INT
)
AS
     BEGIN
         -- Fill the table variable with the rows for your result set        
         INSERT INTO @RequirementIDs
                SELECT DISTINCT
                       RM.RequirementID
                FROM RequirementMaster RM WITH (NOLOCK) --ON RM.RequirementID = S1.RequirementID
                     INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.RequirementID = RM.RequirementID
                     INNER JOIN ClientHiringManagerMaster CHMM WITH (NOLOCK) ON CHMM.ClientHiringManagerID = RHMT.ClientHiringManagerID
                     INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserEmail = CHMM.Email
                WHERE UM.UserID = @UserID;
         RETURN;
     END;

GO

