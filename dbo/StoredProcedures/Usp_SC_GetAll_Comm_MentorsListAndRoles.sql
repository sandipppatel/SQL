
CREATE PROCEDURE [Usp_SC_GetAll_Comm_MentorsListAndRoles]
-- =============================================
-- Author:		Aravindhan
-- Create date: 07-Mar-2023
-- Description:	Get All mentees list and roles
-- EXEC Usp_SC_GetAll_Comm_MentorsListAndRoles 1272,3760

-- =============================================
@CommunityGroupID AS INT = 0
,@CommunityClientID AS INT = 0
,@MenteeID AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY

	
			SELECT 	
			CR.RequestedBy AS Mentors
			,CR.CommunityGroupID			
			,CMM.CommunityMemberID
		   ,CMM.Email
		   ,CMP.FirstName
		   ,CMP.LastName	  
		   ,CMP.Location
		   , CMM.RegisteredDate as JoinedDate

		   ,RoleName= ( SELECT STUFF((SELECT  DISTINCT ','+ LTRIM(RTRIM(CRM.CommunityRoleText))
		   
			FROM CommunityGroupMemberRoleTxn cgmr
				LEFT JOIN CommunityMemberGroup cmg
					ON cmg.CommunityGroupID = cgmr.CommunityGroupID
					AND cmg.CommunityMemberID=cgmr.CommunityMemberID
				LEFT JOIN CommunityRoleMaster CRM
				on CRM.CommunityRoleID = cgmr.CommunityRoleID

				WHERE  
				
				--AND CMG.CommunityMemberID = @CommunityMemberID  
				 CMG.CommunityMemberID = CR.RequestedBy 
				--AND cgmr.CommunityGroupID = @CommunityGroupID
				AND ISNULL(cgmr.MemberActionID,2)=2
				FOR XML PATH('')), 1, 1, '') )
		   
		   ,CDM.CommunityDepartmentName 
		   ,CMD.CommunityDepartmentID AS DepartmentID
		   ,CRD.CommunityJobTitleName AS  JobTitleText
		   ,CommunityClientName	   
		   ,CMA.IsActive
		   ,CFOM.ObjectFileName AS FileName
		   ,CFOM.ObjectFileType AS FileType
		   ,CFOM.ObjectFileExtension AS FileExtension
		   ,CFOM.ObjectFileContent AS FileContent
		    ,COUNT(0) over() AS TotalCount
			 from CommunityRequest CR
		INNER JOIN CommunityRequestDetail CRD
			ON CRD.CommunityRequestID = CR.CommunityRequestID
		INNER JOIN CommunityMemberMaster CMM WITH(NOLOCK) 
			ON CMM.CommunityMemberID = CR.RequestedBy
		INNER JOIN CommunityClientMemberTxn CCMT WITH(NOLOCK)
			ON CCMT.CommunityMemberID=CMM.CommunityMemberID	
		INNER JOIN CommunityClient CC WITH(NOLOCK)
			ON CC.CommunityClientID=CCMT.CommunityClientID		
		
		 

		INNER JOIN CommunityMemberProfile CMP WITH(NOLOCK)
			ON CMP.CommunityMemberID=CMM.CommunityMemberID	
					
		LEFT JOIN CommunityMemberDepartment CMD WITH(NOLOCK)
			ON CMD.CommunityMemberID = CMM.CommunityMemberID
		LEFT JOIN CommunityMemberDepartment CMDT WITH(NOLOCK)
			ON CMDT.CommunityMemberID = CMM.CommunityMemberID
		LEFT JOIN CommunityDepartmentMaster CDM WITH(NOLOCK)
			ON CDM.CommunityDepartmentID = CMDT.CommunityDepartmentID

		LEFT JOIN CommunityMemberProfilePic CMPP WITH (NOLOCK)
			ON CMPP.CommunityMemberProfileID = CMP.CommunityMemberProfileID

		INNER  JOIN CommunityMemberActivation CMA WITH(NOLOCK)
			ON CMA.CommunityMemberID=CMM.CommunityMemberID

		LEFT JOIN CommunityFileObjectMaster CFOM WITH (NOLOCK)
			ON  CFOM.CommunityFileObjectID=CMPP.CommunityFileObjectID 

	  
			where CR.IsApprove = 1			
			AND CR.CommunityRequestTypeID = 2
			AND CRD.MentorId = 2172 -- @MenteeID
			--AND CC.CommunityClientName = @CommunityClientID
			--AND CR.CommunityGroupID = @CommunityGroupID


	
	END TRY
	BEGIN CATCH	  
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

