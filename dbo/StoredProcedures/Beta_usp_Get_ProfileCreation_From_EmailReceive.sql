CREATE PROCEDURE [Beta_usp_Get_ProfileCreation_From_EmailReceive]
-- =============================================
-- Author:		nikita
-- Create date: 16-09-2015
-- Description:get EmailReceiveFromSvcMaster by Id to genrate emailsend template
-- 	Parameters	:	Exec [Beta_usp_Get_ProfileCreation_From_EmailReceive] 487881
-- =============================================
	-- Add the parameters for the stored procedure here	
	@EmailReceiveFromSvcID INT=0 
    
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	
	 SELECT erm.EmailReceiveFromSvcID
			,erm.EmailTo
			,erm.EmailFrom
			,erm.EmailSubject
			,erm.EmailBody
			,erm.BodyType
			,erm.EmailFolderID			
			,erm.CompanyID
			,erm.EmailActualDate
			,erm.FromEmailID
			,CCTo=ISNULL(cc.CCTo,'' )
			,BCCTo=ISNULL(bcc.BCCTo,'') 
			,ER.RequirementID 				                            		
	FROM dbo.EmailReceiveFromSvcMaster erm WITH (NOLOCK)
	LEFT JOIN dbo.EmailReceiveFromSvcCC cc WITH (NOLOCK) 
		ON cc.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID 
	LEFT JOIN dbo.EmailReceiveFromSvcBCC bcc WITH (NOLOCK) 
		ON bcc.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID 
	LEFT JOIN dbo.EmailReceiveFromSvcRequirement ER WITH(NOLOCK)
		ON ER.EmailReceiveFromSvcID=ERM.EmailReceiveFromSvcID
	WHERE erm.EmailReceiveFromSvcID=@EmailReceiveFromSvcID
	
	UNION 
	SELECT erm.EmailReceiveFromSvcID
			,erm.EmailTo
			,erm.EmailFrom
			,erm.EmailSubject
			,erm.EmailBody
			,erm.BodyType
			,erm.EmailFolderID			
			,erm.CompanyID
			,erm.EmailActualDate
			,erm.FromEmailID
			,CCTo=ISNULL(cc.CCTo,'' )
			,BCCTo=ISNULL(bcc.BCCTo,'') 
			,ER.RequirementID 				                            		
	FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster erm WITH (NOLOCK)
	LEFT JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcCC cc WITH (NOLOCK) 
		ON cc.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID 
	LEFT JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcBCC bcc WITH (NOLOCK) 
		ON bcc.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID 
	LEFT JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcRequirement ER WITH(NOLOCK)
		ON ER.EmailReceiveFromSvcID=ERM.EmailReceiveFromSvcID
	WHERE erm.EmailReceiveFromSvcID=@EmailReceiveFromSvcID



	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

