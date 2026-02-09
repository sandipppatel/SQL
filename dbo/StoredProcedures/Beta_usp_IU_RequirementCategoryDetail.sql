

CREATE PROCEDURE [Beta_usp_IU_RequirementCategoryDetail]
-- =============================================
-- Author		 :	Haresh Kyada
-- Create date	 :	14-Aug-2018
-- Description	 :	Insert/update Requirement Category Detail
-- Parameters	 :	Exec [usp_IU_RequirementCategoryDetail]  
-- =============================================
	-- Add the parameters for the stored procedure here
	@RequirementClientCategory VARCHAR(500) = NULL,
	@RequirementID [int] = 0,
	@CreatedorModifiedBy [INT] = 0,
	@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	
	if @RequirementID > 0 and @RequirementClientCategory IS NOT NULL AND @RequirementClientCategory <> ''
	BEGIN
		IF NOT EXISTS (SELECT 1 FROM RequirementCategoryDetail  WITH (NOLOCK) WHERE RequirementID = @RequirementID)
 		BEGIN
			INSERT INTO  RequirementCategoryDetail 
				   (RequirementClientCategory
				     ,RequirementID
					,CreatedDate
					,CreatedBy
					,CompanyID)
				VALUES
				   (@RequirementClientCategory
				   ,@RequirementID
				   ,GETDATE()
				   ,@CreatedorModifiedBy
				   ,@CompanyID)
		END
		ELSE
		BEGIN
			UPDATE RequirementCategoryDetail  SET RequirementClientCategory = @RequirementClientCategory, 
					ModifiedDate = GETDATE(), ModifiedBy = @CreatedorModifiedBy
					,CompanyID=@CompanyID
				   WHERE RequirementID = @RequirementID  
		END
	END
	  
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

