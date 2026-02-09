CREATE PROCEDURE [Beta_usp_IU_EmployeeRemoteDetailsComments]
-- =============================================
-- Author		: Sweta Rana
-- Create date	: 31-03-2020
-- Description	: Insert or update Employee Remote Details comments
-- Parameters	: 
-- =============================================
@EmploymentRemoteDetailsCommentID INT=0,
@EmploymentOATxnID INT          = 0,
@Comments                VARCHAR(MAX) = 0,
@CreatedDate             DATETIME     = NULL,
@CreatedBy               INT          = NULL,
@CompanyID               TINYINT      = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @ID INT;
                 BEGIN
                     INSERT INTO [dbo].[EmploymentRemoteDetailsComments]
                     ([Comments],
                      [CreatedBy],
                      [CreatedDate],
                      [CompanyID],
				  [EmploymentOATxnID]
                     )
                     VALUES
                     (
                      @Comments,
                      @CreatedBy,
                      GETDATE(),
                      @CompanyID,
				  @EmploymentOATxnID
                     );
                     SET @ID = IDENT_CURRENT('EmploymentRemoteDetailsComments');
                 END;
             SELECT @ID;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

