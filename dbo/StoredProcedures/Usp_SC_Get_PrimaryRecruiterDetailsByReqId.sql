




CREATE PROCEDURE [dbo].[Usp_SC_Get_PrimaryRecruiterDetailsByReqId]
-- =============================================
-- Author:		Brijesh
-- Create date:	23-May-2025
-- Description:	Account Manager detail by its id
-- Parameters:		Exec Usp_SC_Get_PrimaryRecruiterDetailsByReqId  @RequirementId=3666

-- =============================================
-- Add the parameters for the stored procedure here
@RequirementId INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			 SELECT TOP 1
					UM.UserId AS UserID,
					UM.DisplayUserName,
					Um.UserEmail,
					UM.WorkPhone As PhoneNumber		
					from RequirementAssignTxn RAT WITH (NOLOCK)
					INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RAT.UserID 
					WHERE RAT.RequirementID = @RequirementId AND RAT.IsPrimary = 1
					AND RAT.IsRequirementAssignedActive=1

         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

