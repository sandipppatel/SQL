CREATE PROCEDURE [Beta_Usp_Career_IU_ContactListFilters]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 20th July 2020
-- Description	: Insert into ContactMaster using table type 
-- =============================================
@ContactListID        INT               = 0,
@ContactProjectMasterID INT               = 0,
@ClientID           VARCHAR(1000) = NULL,-- INT      = 0,
@ActionID           VARCHAR(200) = NULL, --INT      = 0,
@HiringStatusID     VARCHAR(200) = NULL, --INT      = 0,
@EmploymentStatusID VARCHAR(500) = NULL,--INT      = 0,
@CategoryID         VARCHAR(500) = NULL,
@StartDate          DATETIME = NULL,
@EndDate            DATETIME = NULL,
@CreatedBy            INT               = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             BEGIN TRANSACTION;
             DECLARE @ID INT = 0;
             
             IF(NOT EXISTS
               (
                   SELECT 1 FROM ContactListFilters WITH (NOLOCK) WHERE  ContactListID = @ContactListID
               )
                AND @ContactListID > 0)
                 BEGIN
                    INSERT INTO [dbo].[ContactListFilters]
           ([ContactListID]
           ,[ContactProjectMasterID]
           ,[ClientIDs]
           ,[CategoryIDs]
           ,[ActionIDs]
           ,[HiringStatusIDs]
           ,[EmploymentStatusIDs]
           ,[CreatedBy]
           ,[CreatedDate])
     VALUES
           (@ContactListID
           ,@ContactProjectMasterID
           ,@ClientID
           ,@CategoryID
           ,@ActionID
           ,@HiringStatusID
           ,@EmploymentStatusID
           ,@CreatedBy
           ,GETDATE()) 
                    SET @ID=IDENT_CURRENT('ContactListFilters') 
                 END;
				 ELSE
				 BEGIN
					UPDATE [dbo].[ContactListFilters]
   SET [ContactListID] = @ContactListID
      ,[ContactProjectMasterID] = @ContactProjectMasterID
      ,[ClientIDs] = @ClientID
      ,[CategoryIDs] = @CategoryID
      ,[ActionIDs] = @ActionID
      ,[HiringStatusIDs] = @HiringStatusID
      ,[EmploymentStatusIDs] = @EmploymentStatusID
      ,[ModifiedBy] = @CreatedBy
      ,[ModifiedDate] = GETDATE()
 WHERE ContactListID = @ContactListID

  SELECT @ID=ContactListFiltersID FROM ContactListFilters WITH (NOLOCK) WHERE  ContactListID = @ContactListID
				 END
             COMMIT TRANSACTION;
             SELECT @ID;
         END TRY
         BEGIN CATCH
             IF @@ERROR <> 0
                 ROLLBACK TRANSACTION;
             EXEC dbo.Usperrorhandling;
             SELECT 0;
         END CATCH;
     END;

GO

