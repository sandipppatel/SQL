CREATE PROCEDURE[Usp_Service_InsuranceEligibility_Html]
/*
	Author		:	Haresh 
	Update date	:	19/01/2018
	Description	:	List of Candidate has Eligible for Insurance ...
					1st NOV - Exclude Talon and Viaquest candidate from the notification
 	Parameters	:	Exec [Usp_Service_InsuranceEligibility_Html]
*/
AS
BEGIN
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		
		DECLARE @body VARCHAR(MAX)
		
		SELECT @body = CONVERT(NVARCHAR(MAX), (SELECT
		(SELECT 'No' AS th 
		,'Client Name' AS th
		,'Job Code' AS th 
		,'Candidate' AS th 
		,'Start Date' AS th 
		,'End Date' AS th 
		,'Insurance Eligibility' AS th 
		,'Bill Rate' AS th 
		,'Pay Rate' AS th 
		,'Account Manager' AS th 
		FOR XML RAW('tr'), ELEMENTS, TYPE) AS 'thead',
			(
		SELECT 
		 RANK() OVER (ORDER BY s.selectionID desc) AS td, 
		  '' AS [*]
		 ,client.ClientName AS td
		 ,'' AS [*]
	 
		 ,RM.RequirementCode AS td
		 ,'' AS [*]

		 ,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.Email) AS td
		 ,'' AS [*]

		 ,convert(varchar(20),Emp.EmploymentStartDate ,101)AS td
		 ,'' AS [*]
	 
		 ,convert(varchar(20),a.EmploymentExpectedEndDate ,101)AS td
		 ,'' AS [*]

	
		 ,( SELECT  'https://www.sourcepros.com/HumanResource/employeedetails?selid='+rtrim(ltrim(str(s.SelectionID)))+'&etxnid='+rtrim(ltrim(str(a.EmploymentOATXNID)))
		  as [@href]
			, (SELECT 'Employment' FOR XML PATH(''))
			FOR XML PATH('a'), type) AS td		
		 ,'' AS [*]

		 ,emp.BillRate AS td
		 ,'' AS [*]

		 ,emp.PayRate AS td
		 ,'' AS [*]

		 ,AM.DisplayUserName AS td
		 ,'' AS [*]
								
	FROM Selection S WITH(NOLOCK)
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
				LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
				LEFT OUTER JOIN UserMaster AM WITH (NOLOCK)	ON AM.UserID=RUT.AccountManager
				INNER JOIN ClientMaster client WITH(NOLOCK) ON client.ClientID = RM.ClientID
				INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
				INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
				left join CandidatePortal CP WITH(NOLOCK) ON CP.CandidateID = CM.CandidateID
				INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = S.SelectionID
				INNER JOIN MultipleSelection Ms WITH(NOLOCK) ON Ms.SelectionID = S.SelectionID
				INNER JOIN OfferAcceptedTXN oxTxn WITH(NOLOCK) ON oxTxn.MultipleSelectionID = Ms.MultipleSelectionID
				INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = oxTxn.OfferAcceptedID
				INNER JOIN EmploymentOfferAcceptedTXN eoTxn WITH(NOLOCK) ON eoTxn.OfferAcceptedTXNID = oxTxn.OfferAcceptedTXNID
				INNER JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK) ON EPSD.EmploymentOATXNID = eoTxn.EmploymentOATXNID  
				INNER JOIN Employment emp WITH(NOLOCK) ON emp.EmploymentOATXNID = eoTxn.EmploymentOATXNID
				LEFT OUTER JOIN (
					SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
					RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank
					FROM EmploymentEnd 				
					) a ON a.EmploymentOATXNID = eoTxn.EmploymentOATXNID	AND destrank=1
				WHERE SS.ActionID = 7
					AND Ms.ActionTaken = 7
					AND OAM.HiringStatusID = 2
					AND DATEDIFF(Day, emp.EmploymentStartDate, GetDate()) = 1065 --We have to change this service effective 1/1/2018 and the reminder should come on 50th day from start date 
					AND a.EmploymentExpectedEndDate >= CONVERT(DATETIME, GETDATE())
					and EPSD.EmploymentProjectStatusMasterID = 1
					AND client.ClientAccountTypeID = 1 ------  ONLY FOR RCI CA
				    AND CP.PortalNameID NOT IN (11,12,17) ------  NOT FOR VETERANCE CANDIDATE ( 11 = RCI Veteran, 12 = SourceVets (ViaQuest), 17 = ViaQuest(Payroll))
				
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

