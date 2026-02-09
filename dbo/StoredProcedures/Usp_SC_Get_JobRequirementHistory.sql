
CREATE PROCEDURE [Usp_SC_Get_JobRequirementHistory]
-- =============================================
-- Author:		Vishakha Thorave
-- Create date:	21/04/2021
-- Description:	Get Job Requirements
-- EXEC Usp_SC_Get_JobRequirementHistory 47333
-- =============================================
-- Add the parameters for the stored procedure here
@RequirementID INT = 0
AS
     BEGIN
         SET NOCOUNT ON;
            BEGIN TRY 
			select top (10)		
			  convert(varchar, RU.LogDate ,107) as UpdatedDate,
			  U.DisplayUserName as UpdatedBy,   
			    FORMAT(RU.LogDate, 'hh:mm tt') UpdatedOn   
              from RequirementUserLog RU with (nolock) 
			  inner join UserMaster U with (nolock) on RU.UserID = U.UserID
			  where RequirementID =@RequirementID
			  order by RU.LogDate desc
            END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
         SET NOCOUNT OFF;
     END

GO

