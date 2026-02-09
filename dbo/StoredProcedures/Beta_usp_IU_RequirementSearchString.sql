
CREATE PROCEDURE [Beta_usp_IU_RequirementSearchString]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: Insert/Update RequirementSearchString
-- Parameters	: Exec [Usp_IU_RequirementSearchString]
-- =============================================
		@RequirementSearchStringID int = 0        	
		,@SearchString VARCHAR(1000)=null	
		,@RequirementID	INT=0
		,@UserID INT=0
		,@CompanyID TINYINT=NULL

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
			IF NOT EXISTS (SELECT 1 FROM RequirementSearchString WITH (NOLOCK) WHERE RequirementSearchStringID= @RequirementSearchStringID)
 				BEGIN
					INSERT INTO  RequirementSearchString(SearchString,RequirementID,UserID,CreatedDate,CompanyID )
					VALUES(@SearchString,@RequirementID,@UserID,GETDATE(),@CompanyID )
				END
			ELSE
				BEGIN
					UPDATE RequirementSearchString 
									Set SearchString=@SearchString, RequirementID= @RequirementID, 
									UserID = @UserID
									,CompanyID=@CompanyID
								where RequirementSearchStringID= @RequirementSearchStringID
					
				END	
			--EXEC Beta_Usp_Get_Requirement_Keywords @RequirementID
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

