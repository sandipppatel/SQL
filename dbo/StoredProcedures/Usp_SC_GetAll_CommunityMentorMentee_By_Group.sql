
CREATE PROCEDURE [Usp_SC_GetAll_CommunityMentorMentee_By_Group]
-- =============================================
-- Author:		Vishakha Thorave
-- Create date: 09-03-2023
-- Description:	Get All Community Members by Role
-- EXEC Usp_SC_GetAll_CommunityMentorMentee_By_Group 1297,5,null, 9667
-- =============================================
@CommunityGroupID AS INT = 0,
@CommunityRoleID AS INT = 0,
@SearchString AS VARCHAR(100) = null,
@UserId AS INT = 0,
@PageNo INT= 1,
@PageSize INT= 10
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY

	IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize =20
			END
		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		IF(@SearchString Is not null)
		  BEGIN
               SELECT
		            G.CommunityMemberID,
		            M.Email,
		            P.FirstName+' '+P.LastName Name,
		            P.Location,
		            JT.CommunityJobTitleName,
		            DM.CommunityDepartmentName,
				    Requests.IsApprove,
				    MenberRoles= ( SELECT STUFF((SELECT  DISTINCT ','+ LTRIM(RTRIM(CRM.CommunityRoleText))		   
			                         FROM CommunityGroupMemberRoleTxn cgmr
			                       LEFT JOIN CommunityMemberGroup cmg
					                  ON cmg.CommunityGroupID = cgmr.CommunityGroupID
					                  AND cmg.CommunityMemberID=cgmr.CommunityMemberID
				                   LEFT JOIN CommunityRoleMaster CRM
				                   on CRM.CommunityRoleID = cgmr.CommunityRoleID
				                   WHERE  							
				                    CMG.CommunityMemberID = G.CommunityMemberID
				                   AND cgmr.CommunityGroupID =  @CommunityGroupID
				                   AND ISNULL(cgmr.MemberActionID,2)=2
				                   FOR XML PATH('')), 1, 1, '') )
                  ,G.JoinedDate
				  ,CFOM.ObjectFileName AS FileName
				  ,CFOM.ObjectFileType AS FileType
				  ,CFOM.ObjectFileExtension AS FileExtension
				  ,CFOM.ObjectFileContent AS FileContent
				  --,CASE
      --               WHEN @CommunityRoleID = 5 THEN CMC.OpenForMentorship
      --               WHEN @CommunityRoleID = 6 THEN CMC.LookingForMentors 
      --             END AS EnableforMentorship
		      from CommunityMemberGroup G with(nolock) 
		      inner join CommunityMemberMaster M with(nolock) 
	           on G.CommunityMemberID = M.CommunityMemberID
		      inner join CommunityMemberProfile P with(nolock) 
		         on G.CommunityMemberID = P.CommunityMemberID
		      inner join CommunityGroupMemberRoleTxn RT with(nolock) 
		         on RT.CommunityMemberID = P.CommunityMemberID 
				 and rT.CommunityRoleID =@CommunityRoleID and rt.CommunityGroupID =@CommunityGroupID  
			  LEFT JOIN CommunityMemberConfiguration CMC WITH (NOLOCK)
				 ON M.CommunityMemberID=CMC.CommunityMemberID  
		      left join CommunityMemberJobTitle JT with(nolock) 
		         on JT.CommunityMemberID = P.CommunityMemberID 
		      left join CommunityMemberDepartment D with(nolock) 
		         on JT.CommunityMemberID = D.CommunityMemberID 
	          left join CommunityDepartmentMaster DM with(nolock) 
		         on D.CommunityDepartmentID = DM.CommunityDepartmentID 
			  LEFT JOIN CommunityMemberProfilePic CMPP WITH (NOLOCK)
				 ON CMPP.CommunityMemberProfileID = P.CommunityMemberProfileID		
			  LEFT JOIN CommunityFileObjectMaster CFOM WITH (NOLOCK)
				 ON CFOM.CommunityFileObjectID=CMPP.CommunityFileObjectID
		      left join (SELECT MentorId as CommunityMemberID,isnull(CR.IsApprove,0) as IsApprove,RequestedBy
                              FROM CommunityRequest CR WITH (NOLOCK) 
                           inner join CommunityRequestDetail  CRD WITH (NOLOCK)
                              ON CRD.CommunityRequestID =CR.CommunityRequestID
                            WHERE CR.CommunityGroupID = @CommunityGroupID 
                               and isnull(CR.IsApprove,0) =0
                         )Requests ON Requests.CommunityMemberID = M.CommunityMemberID and Requests.RequestedBy= @userid  				 			
              where G.CommunityGroupID = @CommunityGroupID	
		      and RT.CommunityRoleID = @CommunityRoleID and RT.MemberActionID = 2
			   and	((@CommunityRoleID=5 and CMC.LookingForMentors = 1) or (@CommunityRoleID ! =5 and 1 = 1))
				and ((@CommunityRoleID=4 and CMC.OpenForMentorship = 1) or (@CommunityRoleID ! =4 and 1 = 1))
			  and P.FirstName like '%'+@SearchString +'%' 
			UNION 
			  SELECT
		         G.CommunityMemberID,
		         M.Email,
		         P.FirstName+' '+P.LastName Name,
		         P.Location,
		         JT.CommunityJobTitleName,
		         DM.CommunityDepartmentName,
				 Requests.IsApprove,
				 MenberRoles= ( SELECT STUFF((SELECT  DISTINCT ','+ LTRIM(RTRIM(CRM.CommunityRoleText))
			  FROM CommunityGroupMemberRoleTxn cgmr
				LEFT JOIN CommunityMemberGroup cmg
					ON cmg.CommunityGroupID = cgmr.CommunityGroupID
					AND cmg.CommunityMemberID=cgmr.CommunityMemberID
				LEFT JOIN CommunityRoleMaster CRM
				on CRM.CommunityRoleID = cgmr.CommunityRoleID
				WHERE  
				--AND CMG.CommunityMemberID = @CommunityMemberID  
				 CMG.CommunityMemberID = M.CommunityMemberID
				AND cgmr.CommunityGroupID = @CommunityGroupID
				AND ISNULL(cgmr.MemberActionID,2)=2
				FOR XML PATH('')), 1, 1, '') )
		         ,G.JoinedDate
				  ,CFOM.ObjectFileName AS FileName
				   ,CFOM.ObjectFileType AS FileType
				   ,CFOM.ObjectFileExtension AS FileExtension
				   ,CFOM.ObjectFileContent AS FileContent
		      from CommunityMemberGroup G with(nolock) 
		      inner join CommunityMemberMaster M with(nolock) 
	           on G.CommunityMemberID = M.CommunityMemberID
		      inner join CommunityMemberProfile P with(nolock) 
		         on G.CommunityMemberID = P.CommunityMemberID 
		      inner join CommunityGroupMemberRoleTxn RT with(nolock) 
		         on RT.CommunityMemberID = P.CommunityMemberID
			  and rT.CommunityRoleID =@CommunityRoleID and rt.CommunityGroupID =@CommunityGroupID  
			  LEFT JOIN CommunityMemberConfiguration CMC WITH (NOLOCK)
				 ON M.CommunityMemberID=CMC.CommunityMemberID   
		      left join CommunityMemberJobTitle JT with(nolock) 
		         on JT.CommunityMemberID = P.CommunityMemberID 
		      left join CommunityMemberDepartment D with(nolock) 
		         on JT.CommunityMemberID = D.CommunityMemberID 
	          left join CommunityDepartmentMaster DM with(nolock) 
		         on D.CommunityDepartmentID = DM.CommunityDepartmentID 
			  LEFT JOIN CommunityMemberProfilePic CMPP WITH (NOLOCK)
					ON CMPP.CommunityMemberProfileID = P.CommunityMemberProfileID		
				LEFT JOIN CommunityFileObjectMaster CFOM WITH (NOLOCK)
				ON  CFOM.CommunityFileObjectID=CMPP.CommunityFileObjectID 
               left join (SELECT MentorId as CommunityMemberID,isnull(CR.IsApprove,0) as IsApprove,RequestedBy
                              FROM CommunityRequest CR WITH (NOLOCK) 
                           inner join CommunityRequestDetail  CRD WITH (NOLOCK)
                              ON CRD.CommunityRequestID =CR.CommunityRequestID
                            WHERE CR.CommunityGroupID = @CommunityGroupID 
                               and isnull(CR.IsApprove,0) =0
                         )Requests ON Requests.CommunityMemberID = M.CommunityMemberID and Requests.RequestedBy= @userid 
              where G.CommunityGroupID = @CommunityGroupID	
		      and RT.CommunityRoleID = @CommunityRoleID and RT.MemberActionID = 2
			  and ((@CommunityRoleID=5 and CMC.LookingForMentors = 1) or (@CommunityRoleID ! =5 and 1 = 1))
			  and ((@CommunityRoleID=4 and CMC.OpenForMentorship = 1) or (@CommunityRoleID ! =4 and 1 = 1))
			  and P.LastName like '%'+@SearchString +'%'

               ORDER BY G.JoinedDate DESC OFFSET @firstRecord ROWS
               FETCH NEXT @pageSize ROWS ONLY
		  END
		ELSE
		   BEGIN
             select 
		   G.CommunityMemberID,
		   M.Email,
		   P.FirstName+' '+P.LastName Name,
		   P.Location,
		   JT.CommunityJobTitleName,
		   DM.CommunityDepartmentName,
		   Requests.IsApprove,
		   MenberRoles= ( SELECT STUFF((SELECT  DISTINCT ','+ LTRIM(RTRIM(CRM.CommunityRoleText))		   
			FROM CommunityGroupMemberRoleTxn cgmr
				LEFT JOIN CommunityMemberGroup cmg
					ON cmg.CommunityGroupID = cgmr.CommunityGroupID
					AND cmg.CommunityMemberID=cgmr.CommunityMemberID
				LEFT JOIN CommunityRoleMaster CRM
				on CRM.CommunityRoleID = cgmr.CommunityRoleID

				WHERE  							
				 CMG.CommunityMemberID = G.CommunityMemberID
				AND cgmr.CommunityGroupID =  @CommunityGroupID
				AND ISNULL(cgmr.MemberActionID,2)=2
				FOR XML PATH('')), 1, 1, '') )
		   ,G.JoinedDate
		     ,CFOM.ObjectFileName AS FileName
				   ,CFOM.ObjectFileType AS FileType
				   ,CFOM.ObjectFileExtension AS FileExtension
				   ,CFOM.ObjectFileContent AS FileContent
		from CommunityMemberGroup G with(nolock) 
		inner join CommunityMemberMaster M with(nolock) 
	     on G.CommunityMemberID = M.CommunityMemberID
		inner join CommunityMemberProfile P with(nolock) 
		   on G.CommunityMemberID = P.CommunityMemberID 
		inner join CommunityGroupMemberRoleTxn RT with(nolock) 
		   on RT.CommunityMemberID = P.CommunityMemberID
		   and rT.CommunityRoleID =@CommunityRoleID and rt.CommunityGroupID =@CommunityGroupID  
		LEFT JOIN CommunityMemberConfiguration CMC WITH (NOLOCK)
		   ON M.CommunityMemberID=CMC.CommunityMemberID   
		left join CommunityMemberJobTitle JT with(nolock) 
		   on JT.CommunityMemberID = P.CommunityMemberID 
		left join CommunityMemberDepartment D with(nolock) 
		   on JT.CommunityMemberID = D.CommunityMemberID 
	    left join CommunityDepartmentMaster DM with(nolock) 
		   on D.CommunityDepartmentID = DM.CommunityDepartmentID 

		 LEFT JOIN CommunityMemberProfilePic CMPP WITH (NOLOCK)
					ON CMPP.CommunityMemberProfileID = P.CommunityMemberProfileID		
		LEFT JOIN CommunityFileObjectMaster CFOM WITH (NOLOCK)
		ON  CFOM.CommunityFileObjectID=CMPP.CommunityFileObjectID 
		left join (SELECT MentorId as CommunityMemberID,isnull(CR.IsApprove,0) as IsApprove,RequestedBy
                              FROM CommunityRequest CR WITH (NOLOCK) 
                           inner join CommunityRequestDetail  CRD WITH (NOLOCK)
                              ON CRD.CommunityRequestID =CR.CommunityRequestID
                            WHERE CR.CommunityGroupID = @CommunityGroupID 
                               and isnull(CR.IsApprove,0) =0
                         )Requests ON Requests.CommunityMemberID = M.CommunityMemberID and Requests.RequestedBy= @userid 
        where G.CommunityGroupID = @CommunityGroupID	
		and RT.CommunityRoleID = @CommunityRoleID and RT.MemberActionID = 2
		and ((@CommunityRoleID=5 and CMC.LookingForMentors = 1) or (@CommunityRoleID ! =5 and 1 = 1))
		and ((@CommunityRoleID=4 and CMC.OpenForMentorship = 1) or (@CommunityRoleID ! =4 and 1 = 1))
		ORDER BY G.JoinedDate DESC OFFSET @firstRecord ROWS

		      FETCH NEXT @pageSize ROWS ONLY
		  END
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

