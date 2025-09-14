table 70300 "Test Gen Management"
{
    DataClassification = ToBeClassified;

    fields
    {
        field(1; ID; Integer)
        {
            DataClassification = SystemMetadata;
            AutoIncrement = true;
        }
        field(10; "Table ID"; Integer)
        {
            DataClassification = SystemMetadata;
            TableRelation = AllObjWithCaption."Object ID" where("Object Type" = CONST(Table));
            trigger OnValidate()
            begin
                CalcFields("Table Name");
            end;
        }
        field(11; "Table Name"; Text[30])
        {
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = Lookup("AllObjWithCaption"."Object Name" where("Object Type" = CONST(Table), "Object ID" = field("Table ID")));
        }
        field(12; "Iteration Count"; Integer)
        {
            DataClassification = SystemMetadata;
            InitValue = 1;
            MinValue = 1;
        }
        field(20; "Selected Record"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = "Sales Header"."No." where("Document Type" = CONST(Order));
            /* trigger OnLookup()
            var
                RecordSelectionBuf: Record "Record Selection Buffer";
                RecordSelection: Codeunit "Record Selection";
                Math: Codeunit Math;
            begin
                if "Table ID" = 0 then
                    Error('You must first select a Table ID.');
                if RecordSelection.Open("Table ID", 2147483647, RecordSelectionBuf) then
                    "Selected Record" := StrSubstNo('%1,%2,%3,%4', RecordSelectionBuf."Field 1" + RecordSelectionBuf."Field 2" + RecordSelectionBuf."Field 3" + RecordSelectionBuf."Field 4")
                else
                    "Selected Record" := '';
            end; */
        }
        field(30; Result; Text[100])
        {
            DataClassification = SystemMetadata;
        }
    }

    keys
    {
        key(Key1; ID)
        {
            Clustered = true;
        }
    }
}