CREATE PROCEDURE [Beta_Usp_Career_IU_ContactColumnTxn]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 3rd July 2020
-- Description	: Insert into ContactColumnTxn using table type 
-- =============================================
@ContactListID        INT                  = NULL,
@CreatedOrModifiedBy  INT                  = 0,
@ContactColumnTxnType CONTACTCOLUMNTXNTYPE READONLY
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             BEGIN TRANSACTION;
             IF EXISTS
             (
                 SELECT 1
                 FROM @ContactColumnTxnType
             )
                 BEGIN
                     INSERT INTO [dbo].[ContactColumnTxn]
                     ([ContactListID],
                      [ColumnField],
                      [ColumnName],
                      [CreatedDate],
                      [CreatedBy]
                     )
                            SELECT @ContactListID,
                                   ColumnField,
                                   ColumnName,
                                   GETDATE(),
                                   @CreatedOrModifiedBy
                            FROM @ContactColumnTxnType;
                 END;
             COMMIT TRANSACTION;
             SELECT ContactColumnID,
                    ContactListID,
                    ColumnName
             FROM ContactColumnTxn WITH (NOLOCK)
             WHERE ContactListID = @ContactListID
                   AND ColumnName IN
             (
                 SELECT ColumnName
                 FROM @ContactColumnTxnType
             );
         END TRY
         BEGIN CATCH
             IF @@ERROR <> 0
                 ROLLBACK TRANSACTION;
             EXEC dbo.Usperrorhandling;
             SELECT 0;
         END CATCH;
     END;

GO

