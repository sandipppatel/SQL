

-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: Insert/update RequirementVisa
-- Parameters	: Exec [usp_IU_RequirementVisa]  2, 28319
-- =============================================
CREATE PROCEDURE [Beta_usp_IU_RequirementVisa]
	-- Add the parameters for the stored procedure here		
		@VisaID int = 0,
        @RequirementID int = 0 
		,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	
	If @VisaID <> 0 
	BEGIN
		IF NOT EXISTS (SELECT 1 FROM RequirementVisa  WITH (NOLOCK) WHERE RequirementID = @RequirementID)
 		BEGIN
			INSERT INTO  RequirementVisa 
				   (VisaID
				   ,RequirementID,CompanyID )
				VALUES
				   (@VisaID
				   ,@RequirementID,@CompanyID )
		END
		ELSE
		BEGIN
			UPDATE RequirementVisa  SET VisaID = @VisaID,CompanyID=@CompanyID
				   WHERE RequirementID = @RequirementID  
		END
	END
	     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

