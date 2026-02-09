CREATE PROCEDURE [Beta_Usp_IU_RequirementPortalsPostedOn]
-- =============================================
-- Author		: Sweta Rana
-- Create date	: 27-5-2019
-- Description	: Insert Requirements Posted on portals details
-- =============================================
@RequirementID INT=NULL,
@CreatedOrModifiedBy INT=NULL,
@CompanyID TINYINT=NULL,
@SelectedPortals Beta_RequirementPostedOnPortalsType READONLY
AS
     BEGIN
         BEGIN TRY
		 DECLARE @ID INT=0
		 IF(@RequirementID>0)
		 BEGIN
			DELETE FROM RequirementPostedOnPortalTxn where RequirementID=@RequirementID 
			AND RequirementPostedOn NOT IN (SELECT RequirementPostedOn from @SelectedPortals) 

                INSERT INTO RequirementPostedOnPortalTxn
				(
					RequirementID,
					RequirementPostedOn,
					RequirementPostedText,
					CreatedDate,
					CompanyID,
					ModifiedDate,
					CreatedBy

				)
				SELECT @RequirementID,
				RequirementPostedOn,
				RequirementPostedText,
				GETDATE(),
				@CompanyID,
				GETDATE(),
				@CreatedOrModifiedBy						
				FROM @SelectedPortals
				WHERE RequirementPostedOn NOT IN (
				SELECT RequirementPostedOn  FROM RequirementPostedOnPortalTxn WITH(NOLOCK) where RequirementID=@RequirementID
				)

				SET @ID = IDENT_CURRENT('RequirementPostedOnPortalTxn')
			END
			 
			  SELECT @ID
		   END TRY
        BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
     END;

GO

