
CREATE PROCEDURE [Usp_SC_GetAll_Community_Group_ByMember]
-- =============================================
-- Author		: Vishakha Thorave
-- Create date	: 23/13/2022
-- Description	: Get All Record of community group master by member
--Parameters	: Exec [Usp_SC_GetAll_Community_Group_ByMember] 3756 ,'9564,9543,9541,9540,9539'
@CommunityClientID  INT = 0,
@SearchString AS VARCHAR(100) = null
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			
			   SELECT  GroupName,
					 CM.CommunityGroupID,
					 CreatedBy,
					 Createddate, 
					 GroupDescription,				 
					 IsGroupMember=Gp.CommunityMemberGroupID, 
				     GP.IsActive
					,GroupIcon
					,GroupTag
					,GroupImage
					,MaxMember
					,FileName
					,FileExtension
					,FileType
					,GP.CommunityMemberID
			    FROM CommunityGroupMaster CM WITH(NOLOCK)
			    INNER JOIN  CommunityMemberGroup GP  WITH(NOLOCK) 
					ON CM.CommunityGroupID=GP.CommunityGroupID 						
			    LEFT JOIN CommunityGroupConfiguration CGC WITH(NOLOCK)
					ON CGC.CommunityGroupID=CM.CommunityGroupID
				WHERE CM.CommunityClientID=@CommunityClientID  
					AND CM.IsActive = 1
					AND GP.IsActive = 1
					AND GP.CommunityMemberID IN (SELECT Data FROM DBO.split(@SearchString,','))
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

