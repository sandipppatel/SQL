
CREATE PROCEDURE [Usp_SC_Comm_Get_CommunityRequestDetail] 
-- =============================================
-- Author:		vishakha
-- Create date: 12 March 2024
-- Description:	To Get Mentorship Request
-- Exec Usp_SC_Comm_Get_CommunityRequestDetail 5037
-- =============================================
-- Add the parameters for the stored procedure here
@CommunityRequestDetailID INT = 0
--@CommunityRequestID INT = 0
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
	IF (@CommunityRequestDetailID > 0)
      BEGIN
	      select
	     	 R.ActionTakenBy, 
	     	 R.RequestedBy,
	     	 R.CommunityRequestTypeID,
	     	 R.CommunityGroupID 
	     	 from 
	      CommunityRequest R with(nolock)
	     	Inner join CommunityRequestDetail RD 
	       on R.CommunityRequestID = RD.CommunityRequestID
	     	Where CommunityRequestDetailID = @CommunityRequestDetailID	    
	  END
	--IF (@CommunityRequestID > 0)
 --     BEGIN
	--      select
	--     	 R.ActionTakenBy, 
	--     	 R.RequestedBy,
	--     	 R.CommunityRequestTypeID,
	--     	 R.CommunityGroupID 
	--     	 from 
	--      CommunityRequest R 
	--     	Where CommunityRequestID = @CommunityRequestID	    
	--  END
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling;
	END CATCH
	SET NOCOUNT OFF; 
END

GO

