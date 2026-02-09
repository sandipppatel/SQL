
CREATE PROCEDURE [Usp_IU_SA_RegisterCodeUserMap]
-- =============================================
-- Author:		Vaibhavi Raval
-- Create date:	21-02-2018
-- Description:	RegisterCodeUserMap
-- =============================================
-- Add the parameters for the stored procedure here
@UserId INT = NULL
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @ID INT=
             (
                 SELECT RegisterCodeId
                 FROM RegisterCode
                 WHERE IsActive = 1                       
             );
             -- Insert statements for procedure here
             IF((@ID IS NOT NULL
                 AND @ID <> 0)
                AND (@UserId IS NOT NULL
                     AND @UserId <> 0))
                 BEGIN
                     INSERT INTO RegisterCodeUserMap(RegisterCodeId,CompanyID)
                     VALUES
                     (@ID,
                      @UserId
                     );
                 END;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             IF @@TRANCOUNT > 0
                 EXEC uspErrorHandling;
         END CATCH;
     END;

GO

