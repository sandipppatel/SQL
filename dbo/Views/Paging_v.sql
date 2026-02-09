-- Create the table
--CREATE TABLE dbo.Employees 
--(
-- EmployeeID int identity PRIMARY KEY,
-- FirstName nvarchar(64),
-- LastName nvarchar(64)
--)
--GO

-- Create the view
CREATE VIEW [dbo].[Paging_v]
AS
SELECT distinct rm.RequirementID as ReqId
			,RequirementCode as ReqCode
			,cm.CityName as CName
			,sm.StateName as SName
			,zcm.ZIPCode as ZCode
			,CASE WHEN (rm.RequirementDuration='' OR rm.RequirementDuration IS NULL) THEN 'No Duration' ELSE rm.RequirementDuration END As RequirementDuration		
			,isnull(rr.BillRateFromClient,0) As BillRateFromClient
			,isnull(rr.PayRateToCandidate,0) As PayRateToCandidate
			,isnull(prtm.PayRateTypeText,'') As PayRateType
			,jt.JobTitleText as jttext
			,clm.ClientName as ClNmae
			,(select substring((select ','+SearchString from RequirementSearchString 
				where RequirementID = rm.RequirementID FOR XML PATH('')),2,20000)) As SearchString
			,ruc.RequirementUpdateClientText as UpdateClient
			--,(Select COUNT(*) from RequirementMaster) As TotalCount 
	  FROM	RequirementMaster rm
			--INNER JOIN CTE ON rm.RequirementID = CTE.RequirementID
			LEFT OUTER JOIN RequirementLocation rl  ON rm.RequirementID = rl.RequirementID
			LEFT OUTER JOIN AddressMaster am  ON rl.AddressID = am.AddressID
			LEFT OUTER JOIN ZIPCodeMaster zcm ON am.ZIPCodeID = zcm.ZIPCodeID
			LEFT OUTER JOIN CityMaster cm ON zcm.CityID = cm.CityID
			LEFT OUTER JOIN StateMaster sm ON cm.StateID = sm.StateID
			LEFT OUTER JOIN RequirementRate rr ON rm.RequirementID = rr.RequirementID
			LEFT OUTER JOIN PayRateTypeMaster prtm ON rr.PayRateTypeID = prtm.PayRateTypeID
			LEFT OUTER JOIN JobTitleMaster jt ON rm.JobTitleID = jt.JobTitleID
			LEFT OUTER JOIN ClientMaster clm ON rm.ClientID = clm.ClientID
			LEFT OUTER JOIN RequirementStatusTxn rst ON rm.RequirementID = rst.RequirementID 
			LEFT OUTER JOIN RequirementHiringManagerTxn rhmt ON rm.RequirementID = rhmt.RequirementID
			LEFT OUTER JOIN ClientHiringManagerMaster chmm ON rhmt.ClientHiringManagerID = chmm.ClientHiringManagerID
			LEFT OUTER JOIN DepartmentMaster dm ON chmm.DepartmentID = dm.DepartmentID
			LEFT OUTER JOIN RequirementUserTxn rut  ON rm.RequirementID = rut.RequirementID
			LEFT OUTER JOIN RequirementPriorityStartDate rpsd ON rm.RequirementID = rpsd.RequirementID
			--LEFT OUTER JOIN RequirementPriorityEndDate rped ON rpsd.PriorityID = rped.PriorityID    
			LEFT OUTER JOIN RequirementUpdateClient ruc ON rm.RequirementID = ruc.RequirementID

GO

