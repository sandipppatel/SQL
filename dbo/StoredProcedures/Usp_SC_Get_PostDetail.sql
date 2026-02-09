
CREATE PROCEDURE [Usp_SC_Get_PostDetail]
-- =============================================
-- Author:		vishakha thorave
-- Create date: 14/3/2024
-- Description:	Get Job Details  
--exec [Usp_SC_Get_PostDetail] 2439, 0
-- =============================================
@PostID INT = 0,
@PostCommentByID Int = 0
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
	IF(@PostCommentByID > 0)
	BEGIN
	   Select 
			p.PostedMemberID,
			p.CommunityGroupID,
			c.CommunityMemberID
		from Post p with (nolock)
		left join PostCommentBy C with (nolock)
			On p.PostID =c.PostID 
		where p.IsActive = 1 
			and p.PostID=@PostID
			and c.PostCommentByID = @PostCommentByID
    END
	ELSE
	BEGIN
	   Select 
			p.PostedMemberID,
			p.CommunityGroupID
		from Post p  
		where p.IsActive = 1 
			and p.PostID=@PostID
    END
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling;		 
	END CATCH;
END

GO

