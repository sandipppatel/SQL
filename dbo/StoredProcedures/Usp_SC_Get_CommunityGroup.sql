
CREATE PROCEDURE [Usp_SC_Get_CommunityGroup]
-- =============================================
-- Author		: Vishakha Thorave
-- Create date	: 23/13/2022
-- Description	: Get All Record of community group master
--Parameters	: Exec [Usp_SC_Get_CommunityGroup] 1279 
-- =============================================
@CommunityGroupID  INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			     
                 select 
				    CG.CommunityGroupID,
				    CG.GroupName,
                    CG.GroupDescription,
					CG.CommunityClientID,
					C.FileExtension,
					C.FileName,
					C.FileType,
					C.GroupImage FileContent
				 from CommunityGroupMaster CG left join CommunityGroupConfiguration C 
				 on CG.CommunityGroupID =C.CommunityGroupID
				 where CG.CommunityGroupID = @CommunityGroupID
				 select CommunityModuleMasterID 
				 from CommunityEnableModuleTxn
				 where CommunityGroupID = @CommunityGroupID     
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

