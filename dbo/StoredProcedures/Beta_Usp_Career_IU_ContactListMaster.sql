CREATE PROCEDURE [Beta_Usp_Career_IU_ContactListMaster]
-- =============================================
-- Author : Drashti Patel
-- Create date : 29th May 2020
-- Description : Insert/update Footer Template Master
-- =============================================
-- Add the parameters for the stored procedure here		
@ContactListID       INT          = 0,
@ContactListName     VARCHAR(200) = 0,
@CreatedOrModifiedBy INT          = 0,
@IsActive            BIT          = 1
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
             DECLARE @ID INT= 0;
             IF(@ContactListID = 0)
                 BEGIN
                     IF(@ContactListName <> ''
                        AND @ContactListName IS NOT NULL)
                         BEGIN
                             IF(NOT EXISTS
                               (
                                   SELECT ContactListName
                                   FROM ContactListMaster WITH (NOLOCK)
                                   WHERE ContactListName = @ContactListName
                               ))
                                 BEGIN
                                     INSERT INTO [dbo].[ContactListMaster]
                                     ([ContactListName],
                                      [CreatedBy],
                                      [CreatedDate],
                                      [IsActive]
                                     )
                                     VALUES
                                     (@ContactListName,
                                      @CreatedOrModifiedBy,
                                      GETDATE(),
                                      @IsActive
                                     );
                                     SET @ID = IDENT_CURRENT('ContactListMaster');
                                 END;
                         END;
                 END;
             ELSE
             IF(@ContactListID > 0
                AND @ContactListID IS NOT NULL
                AND (NOT EXISTS
                    (
                        SELECT ContactListName
                        FROM ContactListMaster WITH (NOLOCK)
                        WHERE ContactListName = @ContactListName
                              AND ContactListID <> @ContactListID
                    )))
                 BEGIN
                     UPDATE [dbo].[ContactListMaster]
                       SET
                           [ContactListName] = @ContactListName,
                           [ModifiedBy] = @CreatedOrModifiedBy,
                           [ModifiedDate] = GETDATE(),
                           [IsActive] = @IsActive
                     WHERE ContactListID = @ContactListID;
                     SET @ID = @ContactListID;
                 END;
             SELECT @ID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

