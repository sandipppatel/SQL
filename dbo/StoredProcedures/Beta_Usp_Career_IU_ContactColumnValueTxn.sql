CREATE PROCEDURE [Beta_Usp_Career_IU_ContactColumnValueTxn]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 3rd July 2020
-- Description	: Insert into ContactColumnTxn using table type 
-- =============================================
@ContactID                 INT                       = NULL,
@CreatedOrModifiedBy       INT                       = 0,
@ContactColumnValueTxnType CONTACTCOLUMNVALUETXNTYPE READONLY
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             BEGIN TRANSACTION;
             IF EXISTS
             (
                 SELECT 1
                 FROM @ContactColumnValueTxnType
             )
                 BEGIN
                     INSERT INTO [dbo].[ContactColumnValueTxn]
                     ([ContactID],
                      [ContactColumnID],
                      [ColumnValue],
                      [CreatedDate],
                      [CreatedBy]
                     )
                            SELECT @ContactID,
                                   ContactColumnID,
                                   ColumnValue,
                                   GETDATE(),
                                   @CreatedOrModifiedBy
                            FROM @ContactColumnValueTxnType;
                 END;
             COMMIT TRANSACTION;
             SELECT 1;
         END TRY
         BEGIN CATCH
             IF @@ERROR <> 0
                 ROLLBACK TRANSACTION;
             EXEC dbo.Usperrorhandling;
             SELECT 0;
         END CATCH;
     END;

GO

