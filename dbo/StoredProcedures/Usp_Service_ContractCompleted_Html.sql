CREATE PROCEDURE[dbo].[Usp_Service_ContractCompleted_Html]
/*
Author		 :	Haresh 
Updated ON.	 :	19/01/2018
Description	 :	Candidate Contract Competion 
Parameter		 :	Exec [dbo].[usp_ContractCompleted]
Updated By	 :	Sandip Patel. Due to Some reason Employement project status (EPSD.EmploymentProjectStatusMasterID <> 1) and Employment Expected End Date (DATEDIFF(Day, GetDate(),a.EmploymentExpectedEndDate )>=7 --less then 6 month 
					AND DATEDIFF(Day, GetDate(),a.EmploymentExpectedEndDate )<=30) Condition did not acceptable, It could not return any result. So we need to update Employment Project Status as a CURRENT.
				1st NOV - Exclude Talon and Viaquest candidate from the notification
*/
AS
BEGIN
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		declare @body varchar(max)
		SELECT @body = CONVERT(NVARCHAR(MAX), (SELECT
		--(SELECT 'Please work on the below upcoming end dates & also on the past contract end date cases. '
	 --    +CONVERT(CHAR(20),GETDATE(),101)
		--  FOR XML PATH(''), TYPE) AS 'caption',
    (SELECT 'No' AS th 
		,'Job Code' AS th
		,'Client' AS th 
		,'Job Title' AS th 
		,'Job Description' AS th 
		,'Candidate' AS th 
		,'Start Date' AS th 
		,'End Date' AS th 
		,'Employment' AS th 		
		FOR XML RAW('tr'), ELEMENTS, TYPE) AS 'thead',
    (
    SELECT 
	 RANK() OVER (ORDER BY s.selectionID desc) AS td, 
	  '' AS [*]--hack to allow the use of PATH
	 ,( SELECT  'https://www.sourcepros.com/CandidateMaster/CandidateView/'+rtrim(ltrim(str(s.CandidateID)))
	  as [@href]
		 , (SELECT isnull(RM.RequirementCode ,'')
				FOR XML PATH(''))
		 FOR XML PATH('a'), type) AS td	

	 ,'' AS [*]
	 ,client.ClientName AS td--PATH otherwise concatenates TDs
	 ,'' AS [*]--hack to allow the use of PATH
     ,jtm.JobTitleText AS td--PATH otherwise concatenates TDs
	 ,'' AS [*]--hack to allow the use of PATH 
	 ,LEFT(ISNULL(dbo.udf_StripHTML(Rm.RequirementJobDescription),'--'), 150) + '...' AS td
	 ,'' AS [*]--hack to allow the use of PATH 

	 ,( SELECT  'https://www.sourcepros.com/CandidateMaster/CandidateView/'+rtrim(ltrim(str(s.CandidateID)))
	  as [@href]
		 , (SELECT ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.Email) 
				FOR XML PATH(''))
		 FOR XML PATH('a'), type) AS td	
	 ,'' AS [*]--hack to allow the use of PATH 
	 
	 ,convert(varchar(20),Emp.EmploymentStartDate ,101)AS td
	 ,'' AS [*]--hack to allow the use of PATH 
	 
	 ,convert(varchar(20),a.EmploymentExpectedEndDate ,101)AS td
	 ,'' AS [*]--hack to allow the use of PATH 

     ,( SELECT  'https://www.sourcepros.com/HumanResource/EmployeeDetails?selid='+rtrim(ltrim(str(s.SelectionID)))+'&etxnid='+rtrim(ltrim(str(Etxn.EmploymentOATXNID)))
	  as [@href]
        , (SELECT 'Employment' FOR XML PATH(''))
        FOR XML PATH('a'), type) AS td		
	 ,'' AS [*]--hack to allow the use of PATH 

      FROM Selection S WITH(NOLOCK)
				INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
				INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
				left join CandidatePortal CP WITH(NOLOCK) ON CP.CandidateID = CM.CandidateID
				INNER JOIN ClientMaster client WITH(NOLOCK) ON client.ClientID = RM.ClientID
				INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
				LEFT OUTER JOIN RequirementUserTxn RU WITH(NOLOCK) ON RU.RequirementID = RM.RequirementID
				LEFT OUTER JOIN UserMaster RCuser WITH(NOLOCK) ON RCuser.UserID = RU.ResourceCoordinator
				LEFT OUTER JOIN UserMaster AMuser WITH(NOLOCK) ON AMuser.UserID = RU.AccountManager
				INNER JOIN OfferAcceptedTXN Otxn WITH(NOLOCK) ON Otxn.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN EmploymentOfferAcceptedTXN Etxn WITH(NOLOCK) ON Etxn.OfferAcceptedTXNID = Otxn.OfferAcceptedTXNID
				Left Join EmploymentProjectStatusDetail EPSD with(NOLOCK) ON EPSD.EmploymentOATXNID	 = Etxn.EmploymentOATXNID
				INNER JOIN Employment Emp WITH(NOLOCK) ON Emp.EmploymentOATXNID = Etxn.EmploymentOATXNID
				INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = Otxn.OfferAcceptedID
				INNER JOIN HiringBackgroundAndDrugCheck HBDC WITH(NOLOCK) ON HBDC.OfferAcceptedID = OAM.OfferAcceptedID
				LEFT OUTER JOIN (
					SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
					RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank
					FROM EmploymentEnd 				
					) a ON a.EmploymentOATXNID = Etxn.EmploymentOATXNID	AND destrank=1
					
				LEFT OUTER JOIN ContractCompletionSendMail CCSM WITH(NOLOCK) ON CCSM.CandidateID = S.CandidateID
					AND CCSM.RequirementID = S.RequirementID
				WHERE CCSM.RequirementID IS NULL
					AND MS.ActionTaken = 7
					AND OAM.HiringStatusID = 2
					AND DATEDIFF(Day, GetDate(),a.EmploymentExpectedEndDate )>=7  
					AND DATEDIFF(Day, GetDate(),a.EmploymentExpectedEndDate )<=30
					AND EPSD.EmploymentProjectStatusMasterID = 1
				     AND client.ClientAccountTypeID = 1 ----  ONLY FOR RCI CA
				     AND CP.PortalNameID NOT IN (11,12,17)
      --ORDER BY COUNT(*) DESC
    FOR XML PATH('tr'), ELEMENTS, TYPE
    ) AS 'tbody'
  FOR XML PATH(''), ROOT('table')));

  declare @bb varchar(max)
  select  @bb=
  replace(
  replace(
   replace(replace(@body,'<tr>','<tr style="background-color: #ffffff;" >'),'<td>','<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">') 
  ,'<th>'
  ,'<th style="font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">')
   ,'<table>'
   ,'<table style="font-size: 12px;color: #333333;width: 100%;border-width: 1px;border-color: #dfdfdf;border-collapse: collapse;" border="1">')

   select @bb
   
		
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

