
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 06/01/2015
-- Description	: Insert/Update RequirementSearchString
-- Parameters	: Exec [Usp_IU_RequirementSearchString]
-- =============================================
CREATE PROCEDURE [Usp_IU_RequirementSearchString]
		@RequirementSearchStringID int = 0        	
		,@SearchString varchar(1000)=null	
		,@RequirementID	int=0
		,@UserID	int=0
		,@DeleteSearchStringID varchar(500)=null
		,@Flag int=0


AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	
	 IF(@Flag=1)
		BEGIN
			IF NOT EXISTS (SELECT 1 FROM RequirementSearchString WITH (NOLOCK) WHERE RequirementSearchStringID= @RequirementSearchStringID)
 				BEGIN
					INSERT INTO  RequirementSearchString(SearchString,RequirementID,UserID,CreatedDate)
					VALUES(@SearchString,@RequirementID,@UserID,GETDATE())
				END
			ELSE
				BEGIN
					UPDATE RequirementSearchString 
									Set SearchString=@SearchString, RequirementID= @RequirementID, 
									UserID = @UserID
								where RequirementSearchStringID= @RequirementSearchStringID
					
				END	
			EXEC Usp_Requirement_GetKeywords_Details @RequirementID		
		END
	ELSE IF(@Flag=2)
		BEGIN		
			if(@DeleteSearchStringID is not null and @DeleteSearchStringID<>'')
				BEGIN
				   SELECT TOP 1 @RequirementID=requirementID from RequirementSearchString WITH (NOLOCK)
				    where RequirementSearchStringID in(
					select item from DelimitedSplit8K(@DeleteSearchStringID,','))
					Delete From RequirementSearchString where RequirementSearchStringID in(
					select item from DelimitedSplit8K(@DeleteSearchStringID,','))
					 
					exec Usp_Requirement_GetKeywords_Details @RequirementID		
				End
		END

	ELSE IF(@Flag=3)
		BEGIN			
			SELECT * FROM RequirementSearchString WITH (NOLOCK) WHERE RequirementSearchStringID= @RequirementSearchStringID			
		END     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

