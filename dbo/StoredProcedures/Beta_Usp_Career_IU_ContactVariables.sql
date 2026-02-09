CREATE PROCEDURE [Beta_Usp_Career_IU_ContactVariables]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 7th July 2020
-- Description	: Insert into ContactColumnValueTxn using table type 
-- =============================================
@ContactID                   INT                         = NULL,
@CreatedOrModifiedBy         INT                         = 0,
@ContactColumnValueTxnIUType CONTACTCOLUMNVALUETXNIUTYPE READONLY
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             BEGIN TRANSACTION;
             IF EXISTS
             (
                 SELECT 1
                 FROM @ContactColumnValueTxnIUType
             )
                 BEGIN
                     DECLARE @counter INT;
                     SET @counter = 0;
                     WHILE(@counter <=
                          (
                              SELECT MAX(id)
                              FROM @ContactColumnValueTxnIUType
                          ))
                         BEGIN
                             DECLARE @colValID INT= 0, @colID INT= 0, @colValue VARCHAR(500)= NULL;
                             SELECT @colValID = ContactColumnValueID,
                                    @colID = ContactColumnID,
                                    @colValue = ColumnValue
                             FROM @ContactColumnValueTxnIUType
                             WHERE ID = @counter;
                             IF(@colValID = 0
                                AND NOT EXISTS
                               (
                                   SELECT 1
                                   FROM ContactColumnValueTxn
                                   WHERE ContactColumnID = @colID
                                         AND ContactID = @ContactID
                               ))
                                 BEGIN
                                     INSERT INTO [dbo].[ContactColumnValueTxn]
                                     ([ContactID],
                                      [ContactColumnID],
                                      [ColumnValue],
                                      [CreatedDate],
                                      [CreatedBy]
                                     )
                                     VALUES
                                     (@ContactID,
                                      @colID,
                                      @colValue,
                                      GETDATE(),
                                      @CreatedOrModifiedBy
                                     );
                                 END;
                             ELSE
                             IF(@colValID <> 0
                                AND EXISTS
                               (
                                   SELECT 1
                                   FROM ContactColumnValueTxn
                                   WHERE ContactColumnID = @colID
                                         AND ContactID = @ContactID
                               ))
                                 BEGIN
                                     UPDATE [dbo].[ContactColumnValueTxn]
                                       SET
                                           [ColumnValue] = @colValue,
                                           [ModifiedBy] = @CreatedOrModifiedBy,
                                           [ModifiedDate] = GETDATE()
                                     WHERE ContactColumnValueID = @colValID
                                           AND ColumnValue <> @colValue;
                                 END;
                             SET @counter = @counter + 1;
                         END;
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

