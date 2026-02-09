
CREATE PROCEDURE  [Beta_USP_HolidayConsultantList]
/*
Author		: Shailesh Desai
Created On	: 02/APR/2020
Description	: Candidate Consultant List for holiday wishes...............
Parameters	:
			EXEC  [dbo].Beta_USP_HolidayConsultantList 1,5000,1
*/
	@PageNo INT = 1
	,@PageSize INT = 20
	,@StartDate DATETIME= NULL
    ,@EndDate DATETIME= NULL  
	,@IsCurrentHired bit = 0 ---- 1 = Current Hired and 0 = All Cnsultants
	,@CompanyID TINYINT	= 0
AS
BEGIN
		
		DECLARE @firstRecord INT
		SET @firstRecord = (@pageNo - 1) * @pageSize

		BEGIN TRY
		SET NOCOUNT ON;

		IF @IsCurrentHired = 0 
			BEGIN
			SELECT	DISTINCT
						  CM.CandidateID,
						  CM.CandidateName
						  ,CM.[Address] 
						  ,CM.[Address2] 
						  ,CM.City
						  ,CM.[State]
						  ,CM.ZipCode
						  ,CM.Email as ConsultantsEmail
						  ,ISNULL(Cm.Mobile,'-') Mobile						   
						  ,CLM.ClientName
						  ,RM.RequirementCode
						  ,OAM.OfferAcceptedStartDate
						  ,ISNULL(OAM.OfferAcceptedEndDate,'01/01/1900')OfferAcceptedEndDate
						  ,E.EmploymentStartDate
						  ,EE.EmploymentExpectedEndDate
						  ,ISNULL(LTRIM(RTRIM(UM.DisplayUserName)),'-') as 'AccountManager'
						  ,UM.UserEmail as 'AccountManagerEmail'
						  ,UM.WorkPhone as 'AccountManagerWorkPhone'

						  ,ISNULL(LTRIM(RTRIM(CCT.ClientContactName)),'-') as 'VMSManager'
						  ,CCT.ContactNumber as 'VMSManagerCellPhone'
						  ,CCT.Email  as 'VMSManagerEmail'
						  ,CCTAM.Address1 as 'VMSManagerAddress'

						  ,CHMM.ClientHiringManagerName
						  ,CHMM.Phone AS 'ClientHiringManagerPhone'
						  ,CHMM.Email AS 'ClientHiringManagerEmail'
						  ,CHMAM.Address1 AS 'ClientHiringManagerAddress'
						  ,CHMCTM.CityName AS 'ClientHiringManagerCity'
						  ,CHMSTM.StateShortName AS 'ClientHiringManagerState'
						  ,CHMZM.ZIPCode AS 'ClientHiringManagerZipCode'
						   ,COUNT(0) Over() as TotalCount
						   ,ROW_NUMBER() OVER(Partition by CM.CandidateName order by RM.RequirementCode) RowNum
				   FROM Selection S WITH (NOLOCK)
				   INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
				   INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = MS.SelectionID
				   INNER JOIN vw_CandidateBasicDetail AS CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
				   INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID				   
				   LEFT JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID
				   LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				   LEFT OUTER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
				   LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				   LEFT OUTER JOIN EmploymentMaster EM WITH (NOLOCK) ON EM.EmploymentMasterID = EOATXN.EmploymentMasterID
				   LEFT OUTER JOIN Employment AS E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				   LEFT OUTER JOIN
					 ( SELECT EmploymentOATXNID,
							  EmploymentExpectedEndDate,
							  ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID
												ORDER BY ModifiedDate DESC)destrank
					  FROM EmploymentEnd) EE ON EE.EmploymentOATXNID = EOATXN.EmploymentOATXNID AND destrank=1
				   LEFT OUTER JOIN EmploymentProjectStatusDetail EPST WITH (NOLOCK) ON EPST.EmploymentOATXNID = EOATXN.EmploymentOATXNID				  
				   LEFT OUTER JOIN EmploymentProjectStatusMaster AS EPSM  WITH (NOLOCK) ON EPST.EmploymentProjectStatusMasterID=EPSM.EmploymentProjectStatusMasterID --       Left outer join dbo.EmploymentEnd as EE on EE.EmploymentOATXNID =  EOATXN.OfferAcceptedTXNID
				   
				   Left Outer Join RequirementUserTxn RUT ON RUT.RequirementID = RM.RequirementID
				   Left Outer Join UserMaster UM ON UM.UserID = RUT.AccountManager
				   LEFT JOIN RequirementVMSManager RVM ON RVM.RequirementID = Rm.RequirementID
				   Left Join ClientContactTxn CCT ON CCT.ClientContactTxnID = RVM.ClientContactTxnID
				   Left OUTER JOIN AddressMaster CCTAM WITH (NOLOCK) ON CCTAM.AddressID = CCT.AddressID
				   Left OUTER JOIN ZIPCodeMaster CCTZM WITH (NOLOCK) ON CCTZM.ZIPCodeID = CCTAM.ZIPCodeID
				   Left OUTER JOIN CityMaster CCTCTM WITH (NOLOCK) ON CCTCTM.CityID = CCTZM.CityID
				   Left OUTER JOIN StateMaster CCTSTM WITH (NOLOCK) ON CCTSTM.StateID = CCTCTM.StateID 

				   LEFT OUTER JOIN
					 ( SELECT RequirementID	,
					 ClientHiringManagerID,						  
							  ROW_NUMBER() OVER(PARTITION BY RequirementID
												ORDER BY ClientHiringManagerID DESC)destranks
					  FROM RequirementHiringManagerTxn) RHMT ON RHMT.RequirementID = RM.RequirementID AND destranks=1
				   --LEFT JOIN dbo.RequirementHiringManagerTxn RHM WITH (NOLOCK) ON RHM.RequirementID = RM.RequirementID
				   LEFT JOIN dbo.ClientHiringManagerMaster CHMM WITH (NOLOCK) ON CHMM.ClientHiringManagerID = RHMT.ClientHiringManagerID
				   LEFT JOIN DBO.ClientHiringManagerContactTxn CHMCT WITH (NOLOCK) ON CHMM.ClientHiringManagerID = CHMCT.ClientHiringManagerID
				   Left OUTER JOIN AddressMaster CHMAM WITH (NOLOCK) ON CHMAM.AddressID = CHMCT.AddressID
				   Left OUTER JOIN ZIPCodeMaster CHMZM WITH (NOLOCK) ON CHMZM.ZIPCodeID = CHMAM.ZIPCodeID
				   Left OUTER JOIN CityMaster CHMCTM WITH (NOLOCK) ON CHMCTM.CityID = CHMZM.CityID
				   Left OUTER JOIN StateMaster CHMSTM WITH (NOLOCK) ON CHMSTM.StateID = CHMCTM.StateID

		
				   WHERE MS.ActionTaken=7
						 AND SS.ActionID = 7
						 AND OAM.HiringStatusID = 2 --1
						 AND RM.RequirementCode not like '%test%'
						 AND (CAST(E.EmploymentStartDate AS DATE) 
											BETWEEN  CAST(@StartDate AS DATE)
												AND CAST(@EndDate AS DATE))
						 AND MS.CompanyID = @CompanyID
			END
		ELSE IF @IsCurrentHired = 1
			BEGIN

		SELECT	DISTINCT
						  CM.CandidateID,
						  CM.CandidateName
						  ,CM.[Address] 
						  ,CM.[Address2] 
						  ,CM.City
						  ,CM.[State]
						  ,CM.ZipCode
						  ,CM.Email as ConsultantsEmail
						  ,ISNULL(Cm.Mobile,'-') Mobile						   
						  ,CLM.ClientName
						  ,RM.RequirementCode
						  ,OAM.OfferAcceptedStartDate
						  ,ISNULL(OAM.OfferAcceptedEndDate,'01/01/1900')OfferAcceptedEndDate
						  ,E.EmploymentStartDate
						  ,EE.EmploymentExpectedEndDate
						  ,ISNULL(LTRIM(RTRIM(UM.DisplayUserName)),'-') as 'AccountManager'
						  ,UM.UserEmail as 'AccountManagerEmail'
						  ,UM.WorkPhone as 'AccountManagerWorkPhone'

						  ,ISNULL(LTRIM(RTRIM(CCT.ClientContactName)),'-') as 'VMSManager'
						  ,CCT.ContactNumber as 'VMSManagerCellPhone'
						  ,CCT.Email  as 'VMSManagerEmail'
						  ,CCTAM.Address1 as 'VMSManagerAddress'

						  ,CHMM.ClientHiringManagerName
						  ,CHMM.Phone AS 'ClientHiringManagerPhone'
						  ,CHMM.Email AS 'ClientHiringManagerEmail'
						  ,CHMAM.Address1 AS 'ClientHiringManagerAddress'
						  ,CHMCTM.CityName AS 'ClientHiringManagerCity'
						  ,CHMSTM.StateShortName AS 'ClientHiringManagerState'
						  ,CHMZM.ZIPCode AS 'ClientHiringManagerZipCode'
						   ,COUNT(0) Over() as TotalCount
						   ,ROW_NUMBER() OVER(Partition by CM.CandidateName order by RM.RequirementCode) RowNum
				   FROM Selection S WITH (NOLOCK)
				   INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
				   INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = MS.SelectionID
				   INNER JOIN vw_CandidateBasicDetail AS CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
				   INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID				   
				   LEFT JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID
				   LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				   LEFT OUTER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
				   LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				   LEFT OUTER JOIN EmploymentMaster EM WITH (NOLOCK) ON EM.EmploymentMasterID = EOATXN.EmploymentMasterID
				   LEFT OUTER JOIN Employment AS E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				   LEFT OUTER JOIN
					 ( SELECT EmploymentOATXNID,
							  EmploymentExpectedEndDate,
							  ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID
												ORDER BY ModifiedDate DESC)destrank
					  FROM EmploymentEnd) EE ON EE.EmploymentOATXNID = EOATXN.EmploymentOATXNID AND destrank=1
				   LEFT OUTER JOIN EmploymentProjectStatusDetail EPST WITH (NOLOCK) ON EPST.EmploymentOATXNID = EOATXN.EmploymentOATXNID				  
				   LEFT OUTER JOIN EmploymentProjectStatusMaster AS EPSM  WITH (NOLOCK) ON EPST.EmploymentProjectStatusMasterID=EPSM.EmploymentProjectStatusMasterID --       Left outer join dbo.EmploymentEnd as EE on EE.EmploymentOATXNID =  EOATXN.OfferAcceptedTXNID
				   
				   Left Outer Join RequirementUserTxn RUT ON RUT.RequirementID = RM.RequirementID
				   Left Outer Join UserMaster UM ON UM.UserID = RUT.AccountManager
				   LEFT JOIN RequirementVMSManager RVM ON RVM.RequirementID = Rm.RequirementID
				   Left Join ClientContactTxn CCT ON CCT.ClientContactTxnID = RVM.ClientContactTxnID
				   Left OUTER JOIN AddressMaster CCTAM WITH (NOLOCK) ON CCTAM.AddressID = CCT.AddressID
				   Left OUTER JOIN ZIPCodeMaster CCTZM WITH (NOLOCK) ON CCTZM.ZIPCodeID = CCTAM.ZIPCodeID
				   Left OUTER JOIN CityMaster CCTCTM WITH (NOLOCK) ON CCTCTM.CityID = CCTZM.CityID
				   Left OUTER JOIN StateMaster CCTSTM WITH (NOLOCK) ON CCTSTM.StateID = CCTCTM.StateID 

				   LEFT OUTER JOIN
					 ( SELECT RequirementID	,
					 ClientHiringManagerID,						  
							  ROW_NUMBER() OVER(PARTITION BY RequirementID
												ORDER BY ClientHiringManagerID DESC)destranks
					  FROM RequirementHiringManagerTxn) RHMT ON RHMT.RequirementID = RM.RequirementID AND destranks=1
				   --LEFT JOIN dbo.RequirementHiringManagerTxn RHM WITH (NOLOCK) ON RHM.RequirementID = RM.RequirementID
				   LEFT JOIN dbo.ClientHiringManagerMaster CHMM WITH (NOLOCK) ON CHMM.ClientHiringManagerID = RHMT.ClientHiringManagerID
				   LEFT JOIN DBO.ClientHiringManagerContactTxn CHMCT WITH (NOLOCK) ON CHMM.ClientHiringManagerID = CHMCT.ClientHiringManagerID
				   Left OUTER JOIN AddressMaster CHMAM WITH (NOLOCK) ON CHMAM.AddressID = CHMCT.AddressID
				   Left OUTER JOIN ZIPCodeMaster CHMZM WITH (NOLOCK) ON CHMZM.ZIPCodeID = CHMAM.ZIPCodeID
				   Left OUTER JOIN CityMaster CHMCTM WITH (NOLOCK) ON CHMCTM.CityID = CHMZM.CityID
				   Left OUTER JOIN StateMaster CHMSTM WITH (NOLOCK) ON CHMSTM.StateID = CHMCTM.StateID

		
				   WHERE MS.ActionTaken=7
						 AND SS.ActionID = 7
						 AND OAM.HiringStatusID = 2 
						 AND EPSM.EmploymentProjectStatusMasterID  IN (1,10,11)
						 AND RM.RequirementCode not like '%test%'
						 AND CLM.ClientID <> 110 
						 AND (CAST(E.EmploymentStartDate AS DATE) 
											BETWEEN  CAST(@StartDate AS DATE)
												AND CAST(@EndDate AS DATE))
						 AND MS.CompanyID = @CompanyID						
				
					Order by OAM.OfferAcceptedStartDate DESC
			END

		SET NOCOUNT OFF;
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

