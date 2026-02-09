CREATE PROCEDURE [Beta_usp_Get_KeywordsByRchilliByRequirementID] 
-- --=============================================
--	--Author		: Sweta Rana
--	--Create date	: 5-1-2020
--	--Description	: Get Rchilli Keywords by requirementID
--	--Parameters	:Beta_usp_Get_KeywordsByRchilliByRequirementID
---- --=============================================
--DECLARE
	@RequirementID int = 0,
	@CompanyID tinyint = 0
	
AS
BEGIN
         BEGIN TRY
             SET NOCOUNT ON;	
		   DECLARE @ArtieUser INT=1560	
		   
		   SELECT * FROM RequirementSearchString RS WITH(NOLOCK)
		   WHERE RequirementID=@RequirementID
		   AND UserID=@ArtieUser
		   AND CompanyID=@CompanyID
		    
				
						
		SET NOCOUNT OFF; 
 
		 END TRY
         BEGIN CATCH
			--ROLLBACK  TRANSACTION
             EXEC dbo.Usperrorhandling;
         END CATCH;
END;

GO

