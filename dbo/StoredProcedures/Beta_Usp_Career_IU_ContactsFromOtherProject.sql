CREATE PROCEDURE [Beta_Usp_Career_IU_ContactsFromOtherProject]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 20th July 2020
-- Description	: Insert into ContactMaster using table type 
-- =============================================
@ContactListID        INT               = 0,
@ContactCreatedTypeID INT               = 0,
@CreatedBy            INT               = 0,
@IsActive             BIT               = 1,
@ContactMasterType    CONTACTMASTERTYPE READONLY
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             BEGIN TRANSACTION;
             --Beta_Usp_Career_IU_ContactMaster
             
             IF(EXISTS
               (
                   SELECT 1
                   FROM @ContactMasterType
               )
                AND @ContactListID > 0)
                 BEGIN
                     
                     DECLARE @Counter INT;
                     SET @Counter = 0;
                     WHILE(@Counter <=
                          (
                              SELECT COUNT(1)
                              FROM @ContactMasterType
                          ))
                         BEGIN
                             DECLARE @FName VARCHAR(50)= '', @LName VARCHAR(50)= '', @MNumber VARCHAR(15)= '', @emailID VARCHAR(255)= '';
                             SELECT @FName = FirstName,
                                    @LName = LastName,
                                    @MNumber = Mobile,
                                    @emailID = Email
                             FROM @ContactMasterType
                             WHERE [No] = @Counter;

                             EXEC [Beta_Usp_Career_IU_ContactMaster]
                                  0,
                                  @ContactCreatedTypeID,
                                  @ContactListID,
                                  @FName,
                                  @LName,
                                  @emailID,
                                  @MNumber,
                                  @CreatedBy,
                                  1;
                             SET @Counter = @Counter + 1;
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

