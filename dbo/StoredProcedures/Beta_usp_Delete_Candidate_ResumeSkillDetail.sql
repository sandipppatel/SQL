

CREATE PROCEDURE [Beta_usp_Delete_Candidate_ResumeSkillDetail]

-- =============================================
	-- Author :HARESH KYADA 
	-- Create date	: 21/10/2017
	-- Description	: delete SkillDetail 
--==============================================
--Change History
--Sr,No         Name               Date                 CAB ID/Reason                                                        Changes 
--1)       Sunil Jadhav         24 Aug 2023      New Table [SkillDetailPriorityLevel] for AI Module       Delete  SkillDetailID from SkillDetailPriorityLevel befor SkillDetail
--=============================================
@SkillDetailID INT=0		
AS
BEGIN
	BEGIN TRY

	    DELETE FROM [dbo].SkillDetailWaySkillUsed WHERE SkillDetailID=@SkillDetailID	  
	    DELETE FROM [dbo].[SkillDetailPriorityLevel] WHERE SkillDetailID=@SkillDetailID
		DELETE FROM [dbo].SkillDetail WHERE SkillDetailID=@SkillDetailID
		--DELETE FROM [dbo].SkillDetailWaySkillUsed WHERE SkillDetailID=@SkillDetailID
		
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

