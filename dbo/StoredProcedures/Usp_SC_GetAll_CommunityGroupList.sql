
CREATE PROCEDURE [Usp_SC_GetAll_CommunityGroupList]
-- =============================================
-- Author		: Vishakha Thorave
-- Create date	: 23/13/2022
-- Description	: Get All Record of community group master
--Parameters	: Exec [Usp_SC_GetAll_CommunityGroupList] 5551 ,20
-- =============================================
@CommunityMemberID  INT = 0,
@CommunityClientID  INT = 0,
@SearchString AS VARCHAR(100) = null
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			IF(@SearchString Is not null)
		      BEGIN
                    select  GroupName,
            					 CM.CommunityGroupID,
            					 CreatedBy,
            					 Createddate, 
            					 GroupDescription,				 
            					 IsGroupMember=GP.CommunityMemberGroupID, 
								 GP.IsActive,
								 CG.FileExtension,
					             CG.FileName,
					             CG.FileType,
					             CG.GroupImage FileContent,
            					 (select count(CommunityMemberGroupID)  from CommunityMemberGroup MG WITH(NOLOCK)
            			   where MG.CommunityGroupID = CM.CommunityGroupID And IsActive = 1) MemberCount
            			   from CommunityGroupMaster CM WITH(NOLOCK)
            			   LEFT  JOIN  CommunityMemberGroup GP  WITH(NOLOCK) 
            			   on CM.CommunityGroupID=GP.CommunityGroupID AND CommunityMemberID = @CommunityMemberID
						   Left Join CommunityGroupConfiguration CG on CG.CommunityGroupID = CM.CommunityGroupID
            			   where CM.IsActive = 1 and CommunityClientID=@CommunityClientID and Cm.GroupName like '%'+@SearchString +'%' 
						union
						   select  GroupName,
            					 CM.CommunityGroupID,
            					 CreatedBy,
            					 Createddate, 
            					 GroupDescription,				 
            					 IsGroupMember=CommunityMemberGroupID, 
								 GP.IsActive,
								 CG.FileExtension,
					             CG.FileName,
					             CG.FileType,
					             CG.GroupImage FileContent,
            					 (select count(CommunityMemberGroupID)  from CommunityMemberGroup MG WITH(NOLOCK)
            			    where MG.CommunityGroupID = CM.CommunityGroupID And IsActive = 1) MemberCount
            			    from CommunityGroupMaster CM WITH(NOLOCK)
            			    LEFT  JOIN  CommunityMemberGroup GP  WITH(NOLOCK) 
            			    on CM.CommunityGroupID=GP.CommunityGroupID AND CommunityMemberID = @CommunityMemberID
							Left Join CommunityGroupConfiguration CG on CG.CommunityGroupID = CM.CommunityGroupID
            			    where  CM.IsActive = 1 and CommunityClientID=@CommunityClientID and Cm.GroupDescription like '%'+@SearchString +'%'  
			  END
			ELSE
			  BEGIN
			        select  GroupName,
					 CM.CommunityGroupID,
					 CreatedBy,
					 Createddate, 
					 GroupDescription,				 
					 IsGroupMember=Gp.CommunityMemberGroupID, 
				     GP.IsActive,
					 CG.FileExtension,
					 CG.FileName,
					 CG.FileType,
					 CG.GroupImage FileContent,
					 (select count(CommunityMemberGroupID)  from CommunityMemberGroup MG WITH(NOLOCK)
			    where MG.CommunityGroupID = CM.CommunityGroupID And IsActive = 1) MemberCount
			    from CommunityGroupMaster CM WITH(NOLOCK)
			    LEFT  JOIN  CommunityMemberGroup GP  WITH(NOLOCK) 
			    on CM.CommunityGroupID=GP.CommunityGroupID AND CommunityMemberID = @CommunityMemberID
				Left Join CommunityGroupConfiguration CG on CG.CommunityGroupID = CM.CommunityGroupID
			    where CommunityClientID=@CommunityClientID  and CM.IsActive = 1
			 END	
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

