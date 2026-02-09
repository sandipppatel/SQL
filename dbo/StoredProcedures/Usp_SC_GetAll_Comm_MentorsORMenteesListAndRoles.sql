
CREATE PROCEDURE [Usp_SC_GetAll_Comm_MentorsORMenteesListAndRoles]
-- =============================================
-- Author:		Aravindhan
-- Create date: 21-Mar-2023
-- Description:	Get All mentees/Mentor list and roles
-- EXEC Usp_SC_GetAll_Comm_MentorsORMenteesListAndRoles 1297,3760,9667,2
-- Modified to get the list in othem members

-- =============================================
@CommunityGroupID AS INT = 0
,@CommunityClientID AS INT = 0
,@MentorID AS INT = 0
,@CommunityRequestTypeID AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY

	DECLARE @RequestType INT = 0;
		 
		IF @CommunityRequestTypeID = 2 SET @RequestType = 3
		IF @CommunityRequestTypeID = 3 SET @RequestType = 2
		
			SELECT 	
			CRD.MentorId AS Mentees
			,CRD.CommunityRequestDetailID
			,CRD.IsRequestCancel
			,CR.CommunityGroupID			
			,CMM.CommunityMemberID
		   ,CMM.Email
		   ,CMP.FirstName
		   ,CMP.LastName	  
		   ,CMP.Location
		   , CMM.RegisteredDate as JoinedDate
		   ,CRD.CommunityRequestDetailID

		   ,MenberRoles= ( SELECT STUFF((SELECT  DISTINCT ','+ LTRIM(RTRIM(CRM.CommunityRoleText))
		   
			FROM CommunityGroupMemberRoleTxn cgmr
				LEFT JOIN CommunityMemberGroup cmg
					ON cmg.CommunityGroupID = cgmr.CommunityGroupID
					AND cmg.CommunityMemberID=cgmr.CommunityMemberID
				LEFT JOIN CommunityRoleMaster CRM
				on CRM.CommunityRoleID = cgmr.CommunityRoleID

				WHERE  
				
				--AND CMG.CommunityMemberID = @CommunityMemberID  
				 CMG.CommunityMemberID = CRD.MentorID 
				AND cgmr.CommunityGroupID = @CommunityGroupID
				AND ISNULL(cgmr.MemberActionID,2)=2
				FOR XML PATH('')), 1, 1, '') )
		   
		   ,CDM.CommunityDepartmentName 
		   ,CMD.CommunityDepartmentID AS DepartmentID
		   ,JTM.CommunityJobTitleName AS  JobTitleText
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
			ON CMM.CommunityMemberID = CRD.MentorId
		INNER JOIN CommunityClientMemberTxn CCMT WITH(NOLOCK)
			ON CCMT.CommunityMemberID=CMM.CommunityMemberID	
		INNER JOIN CommunityClient CC WITH(NOLOCK)
			ON CC.CommunityClientID=CCMT.CommunityClientID		
		
		 

		INNER JOIN CommunityMemberProfile CMP WITH(NOLOCK)
			ON CMP.CommunityMemberID=CMM.CommunityMemberID	

		LEFT JOIN CommunityMemberJobTitle JTM with(nolock) 
		      ON JTM.CommunityMemberID = CMM.CommunityMemberID 
					
		LEFT JOIN CommunityMemberDepartment CMD WITH(NOLOCK)
			ON CMD.CommunityMemberID = CMM.CommunityMemberID
		LEFT JOIN CommunityMemberDepartment CMDT WITH(NOLOCK)
			ON CMDT.CommunityMemberID = CMM.CommunityMemberID
		LEFT JOIN CommunityDepartmentMaster CDM WITH(NOLOCK)
			ON CDM.CommunityDepartmentID = CMDT.CommunityDepartmentID

		LEFT JOIN CommunityMemberProfilePic CMPP WITH (NOLOCK)
			ON CMPP.CommunityMemberProfileID = CMP.CommunityMemberProfileID AND CMPP.PictureType = 1

		INNER  JOIN CommunityMemberActivation CMA WITH(NOLOCK)
			ON CMA.CommunityMemberID=CMM.CommunityMemberID

		LEFT JOIN CommunityFileObjectMaster CFOM WITH (NOLOCK)
			ON  CFOM.CommunityFileObjectID=CMPP.CommunityFileObjectID 

	  
			where 
		     CR.IsApprove = 1		AND				 
			 CR.CommunityRequestTypeID = @CommunityRequestTypeID
			AND CR.RequestedBy=  @MentorID
			AND CC.CommunityClientID = @CommunityClientID
			AND CR.CommunityGroupID = @CommunityGroupID
			AND ISNULL(CRD.IsRequestCancel,0) = 0 

		UNION

		SELECT 	
			CR.RequestedBy AS Mentees
			,CRD.CommunityRequestDetailID
			,CRD.IsRequestCancel
			,CR.CommunityGroupID			
			,CMM.CommunityMemberID
		   ,CMM.Email
		   ,CMP.FirstName
		   ,CMP.LastName	  
		   ,CMP.Location
		   , CMM.RegisteredDate as JoinedDate
		   ,CRD.CommunityRequestDetailID

		   ,MenberRoles= ( SELECT STUFF((SELECT  DISTINCT ','+ LTRIM(RTRIM(CRM.CommunityRoleText))
		   
			FROM CommunityGroupMemberRoleTxn cgmr
				LEFT JOIN CommunityMemberGroup cmg
					ON cmg.CommunityGroupID = cgmr.CommunityGroupID
					AND cmg.CommunityMemberID=cgmr.CommunityMemberID
				LEFT JOIN CommunityRoleMaster CRM
				on CRM.CommunityRoleID = cgmr.CommunityRoleID

				WHERE  
				
				--AND CMG.CommunityMemberID = @CommunityMemberID  
				 CMG.CommunityMemberID = CR.RequestedBy 
				AND cgmr.CommunityGroupID = @CommunityGroupID
				AND ISNULL(cgmr.MemberActionID,2)=2
				FOR XML PATH('')), 1, 1, '') )
		   
		   ,CDM.CommunityDepartmentName 
		   ,CMD.CommunityDepartmentID AS DepartmentID
		   ,JTM.CommunityJobTitleName AS  JobTitleText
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

		LEFT JOIN CommunityMemberJobTitle JTM with(nolock) 
		      ON JTM.CommunityMemberID = CMM.CommunityMemberID 
					
		LEFT JOIN CommunityMemberDepartment CMD WITH(NOLOCK)
			ON CMD.CommunityMemberID = CMM.CommunityMemberID
		LEFT JOIN CommunityMemberDepartment CMDT WITH(NOLOCK)
			ON CMDT.CommunityMemberID = CMM.CommunityMemberID
		LEFT JOIN CommunityDepartmentMaster CDM WITH(NOLOCK)
			ON CDM.CommunityDepartmentID = CMDT.CommunityDepartmentID

		LEFT JOIN CommunityMemberProfilePic CMPP WITH (NOLOCK)
			ON CMPP.CommunityMemberProfileID = CMP.CommunityMemberProfileID AND CMPP.PictureType = 1

		INNER  JOIN CommunityMemberActivation CMA WITH(NOLOCK)
			ON CMA.CommunityMemberID=CMM.CommunityMemberID

		LEFT JOIN CommunityFileObjectMaster CFOM WITH (NOLOCK)
			ON  CFOM.CommunityFileObjectID=CMPP.CommunityFileObjectID 

	  
			where 
		     CR.IsApprove = 1		AND				 
			 CR.CommunityRequestTypeID = @RequestType AND
			 CRD.MentorId=  @MentorID
			AND CC.CommunityClientID = @CommunityClientID
			AND CR.CommunityGroupID = @CommunityGroupID
			AND ISNULL(CRD.IsRequestCancel,0) = 0 
	
	END TRY
	BEGIN CATCH	  
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

