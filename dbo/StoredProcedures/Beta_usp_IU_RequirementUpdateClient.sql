
CREATE PROCEDURE [Beta_usp_IU_RequirementUpdateClient]
-- =============================================
	-- Author :HARESH KYADA 
	-- Create date	: 09/13/2017
	-- Description	: Insert/update RequirementUpdateClient
	-- Parameters	: Exec [usp_IU_RequirementUpdateClient]  null, 28319
-- =============================================
@CompanyID TINYINT=NULL 
,@RequirementID int = 0
,@RequirementUpdateClientText  varchar(MAX) = null
		
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	
	If @RequirementUpdateClientText IS NOT NULL AND @RequirementUpdateClientText <> ''
		BEGIN
			IF NOT EXISTS (SELECT 1 FROM RequirementUpdateClient  WITH (NOLOCK) WHERE RequirementID = @RequirementID)
 				BEGIN
					INSERT INTO  RequirementUpdateClient( RequirementUpdateClientText ,RequirementID,CompanyID )
					VALUES(@RequirementUpdateClientText,@RequirementID,@CompanyID )

					UPDATE RequirementMaster SET IsClientUpdated=1 WHERE RequirementID=@RequirementID
				END
			ELSE
				BEGIN
					UPDATE RequirementUpdateClient  SET RequirementUpdateClientText = @RequirementUpdateClientText,CompanyID=@CompanyID
						WHERE RequirementID = @RequirementID  
				END
		END
	ELSE
		BEGIN
			DELETE FROM RequirementUpdateClient  Where RequirementID = @RequirementID  
			UPDATE RequirementMaster SET IsClientUpdated=0 WHERE RequirementID=@RequirementID
		END
	     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

