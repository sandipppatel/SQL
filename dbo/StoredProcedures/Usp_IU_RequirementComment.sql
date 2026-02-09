
CREATE PROCEDURE [Usp_IU_RequirementComment]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 06-11-2015
-- Description	: Insert/update RequirementComment
-- Parameters	: Exec [Usp_IU_RequirementComment]  'Hello Comment' ,23, NULL, 28319
-- =============================================
-- Add the parameters for the stored procedure here		
		@Comment varchar(max) = null,
		@UserID int =0,
        @RequirementID int = 0
		,@DeleteCommentIDs varchar(500)=null
		,@Flag  int =0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	 
	 IF(@Flag=1)
		BEGIN  ----------  Insert the data	
			INSERT INTO  RequirementComment (Comment,UserID,CreatedDate,RequirementID)
				VALUES(@Comment,@UserID, GETDATE(),@RequirementID)
			
			exec Usp_Requirement_GetComment_Details @RequirementID		
		END
	ELSE IF(@Flag=2)
		BEGIN  ----------  Delete the data	
			--print 'delete'	
			if(@DeleteCommentIDs is not null and @DeleteCommentIDs<>'')
				BEGIN
				  select top 1 @RequirementID=requirementID from RequirementComment with (nolock)
				    where RequirementCommentID in(
					select item from DelimitedSplit8K(@DeleteCommentIDs,','))
					Delete From RequirementComment where RequirementCommentID in(
					select item from DelimitedSplit8K(@DeleteCommentIDs,','))
					 
					exec Usp_Requirement_GetComment_Details @RequirementID		
				End
		END
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

