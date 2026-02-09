
CREATE PROCEDURE [Usp_SC_Get_PostCommentDetail]
-- =============================================
-- Author:		vishakha thorave
-- Create date: 14/3/2024
-- Description:	Get Job Details  
--exec [Usp_SC_Get_PostCommentDetail] 
-- =============================================
@PostCommentID Int = 0
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY

	  select 
		 C.CommunityMemberID,
	     P.CommunityGroupID
	  from PostCommentBy C with (nolock)
	  Inner join Post p  with (nolock) 
		on p.PostID =c.PostID
	  where PostCommentByID = @PostCommentID
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling;		 
	END CATCH;
END

GO

