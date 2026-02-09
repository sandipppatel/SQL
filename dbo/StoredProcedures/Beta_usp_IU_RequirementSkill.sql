

CREATE PROCEDURE [Beta_usp_IU_RequirementSkill]
-- =============================================
	-- Author :HARESH KYADA 
	-- Create date	: 09/13/2017
	-- Description: Insert/update RequirementSkill
	-- Parameters	:	Exec [usp_IU_RequirementSkill]  null, null, null, null, 28316
-- =============================================
	-- Add the parameters for the stored procedure here		
@MandatorySkill1  VARCHAR(500) = null,
@MandatorySkill2  VARCHAR(500) = null,
@MandatorySkill3  VARCHAR(500) = null,
@MandatorySkill4  VARCHAR(500) = null,
@RequirementID INT = 0 
,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	
	IF (@MandatorySkill1 IS NOT NULL OR @MandatorySkill1 <> '') OR (@MandatorySkill2 IS NOT NULL OR @MandatorySkill2 <> '') OR (@MandatorySkill3 IS NOT NULL OR @MandatorySkill3 <> '') OR (@MandatorySkill4 IS NOT NULL OR @MandatorySkill4 <> '')
		BEGIN
			IF NOT EXISTS (SELECT 1 FROM RequirementSkill  WITH (NOLOCK) WHERE RequirementID = @RequirementID)
 				BEGIN
					INSERT INTO  RequirementSkill 
						   (MandatorySkill1,MandatorySkill2, MandatorySkill3, MandatorySkill4
						   ,RequirementID,CompanyID )
						VALUES
						   (@MandatorySkill1,@MandatorySkill2, @MandatorySkill3, @MandatorySkill4
						   ,@RequirementID,@CompanyID )
				END
			ELSE
				BEGIN
					UPDATE RequirementSkill  SET MandatorySkill1 = @MandatorySkill1,MandatorySkill2 = @MandatorySkill2, MandatorySkill3 = @MandatorySkill3, MandatorySkill4 = @MandatorySkill4
					,CompanyID=@CompanyID
						   WHERE RequirementID = @RequirementID  
				END
		END
	ELSE 
		BEGIN
			DELETE FROM RequirementSkill WHERE RequirementID = @RequirementID  
		END		
	     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

