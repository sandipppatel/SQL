
CREATE PROCEDURE [Usp_SC_Get_JobCollectionHistory]
-- =============================================
-- Author:		Vishakha Thorave
-- Create date:	02/06/2021
-- Description:	Get Job collection history
-- EXEC Usp_SC_Get_JobCollectionHistory 6725386
-- =============================================
-- Add the parameters for the stored procedure here
@JobCollectionID INT = 0
AS
     BEGIN
         SET NOCOUNT ON;
            BEGIN TRY 
			select top (10)			
			  convert(varchar, l.CreatedDate ,107) as UpdatedDate,
			  U.DisplayUserName as UpdatedBy,   
			  LTRIM(RIGHT(CONVERT(VARCHAR(20), l.CreatedDate, 100), 7)) UpdatedOn
              from JobCollectionLog l with (nolock) 
			  left join UserMaster U with (nolock) on l.CreatedBy = U.UserID
			  where JobCollectionID =@JobCollectionID
			   order by l.CreatedDate desc
            END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
         SET NOCOUNT OFF;
     END

GO

