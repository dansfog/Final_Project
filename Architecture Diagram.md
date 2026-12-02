```mermaid
<!-- Title -->
<mxCell id="title" value="Minecraft Server Deployment on AWS: Active-Standby Multi-AZ with DevSecOps" style="text;html=1;strokeColor=none;fillColor=none;align=center;verticalAlign=middle;whiteSpace=wrap;rounded=0;fontSize=22;fontStyle=1;fontColor=#232F3E;" vertex="1" parent="1">
  <mxGeometry x="300" y="20" width="1000" height="40" as="geometry" />
</mxCell>

<!-- CI/CD & GitOps Box (Left) -->
<mxCell id="cicd-box" value="1. CI/CD &amp; GitOps Pipeline" style="rounded=1;whiteSpace=wrap;html=1;verticalAlign=top;fillColor=#F8F9FA;strokeColor=#546E7A;strokeWidth=2;fontSize=14;fontStyle=1;fontColor=#232F3E;spacingTop=10;" vertex="1" parent="1">
  <mxGeometry x="40" y="150" width="310" height="690" as="geometry" />
</mxCell>

<!-- Developer -->
<mxCell id="dev" value="Developer&#xa;(Terraform &amp; App)" style="shape=mxgraph.aws4.user;sketch=0;outlineConnect=0;fontColor=#232F3E;gradientColor=none;fillColor=#232F3E;strokeColor=none;dashed=0;verticalLabelPosition=bottom;verticalAlign=top;align=center;html=1;fontSize=12;fontStyle=1;aspect=fixed;" vertex="1" parent="1">
  <mxGeometry x="165" y="205" width="60" height="60" as="geometry" />
</mxCell>

<!-- GitHub Repo -->
<mxCell id="github" value="GitHub Repository&#xa;(Pull Request &amp; Branching)" style="rounded=1;whiteSpace=wrap;html=1;fillColor=#24292E;strokeColor=#000000;fontColor=#FFFFFF;fontSize=12;fontStyle=1;" vertex="1" parent="1">
  <mxGeometry x="105" y="325" width="180" height="55" as="geometry" />
</mxCell>

<!-- GitHub Actions Security Gates -->
<mxCell id="gha" value="GitHub Actions (Shift-Left Security)&#xa;• Gitleaks (Secrets Scan)&#xa;• Checkov (IaC Security)&#xa;• Trivy (Container CVE Scan)&#xa;• Build &amp; Push Docker Image" style="rounded=1;whiteSpace=wrap;html=1;fillColor=#FFEBEE;strokeColor=#C62828;strokeWidth=2;fontColor=#B71C1C;fontSize=12;fontStyle=1;align=left;spacingLeft=12;" vertex="1" parent="1">
  <mxGeometry x="65" y="435" width="260" height="125" as="geometry" />
</mxCell>

<!-- AWS OIDC -->
<mxCell id="oidc" value="AWS IAM OIDC&#xa;(Zero Static Credentials)" style="shape=mxgraph.aws4.resourceIcon;resIcon=mxgraph.aws4.identity_and_access_management;labelPosition=center;verticalLabelPosition=bottom;align=center;verticalAlign=top;strokeColor=#ffffff;fillColor=#DD344C;fontColor=#232F3E;fontSize=12;fontStyle=1;" vertex="1" parent="1">
  <mxGeometry x="165" y="625" width="60" height="60" as="geometry" />
</mxCell>

<!-- Players (Top) -->
<mxCell id="players" value="Minecraft Players&#xa;(Internet)" style="shape=mxgraph.aws4.users;sketch=0;outlineConnect=0;fontColor=#232F3E;gradientColor=none;fillColor=#232F3E;strokeColor=none;dashed=0;verticalLabelPosition=bottom;verticalAlign=top;align=center;html=1;fontSize=13;fontStyle=1;aspect=fixed;" vertex="1" parent="1">
  <mxGeometry x="1040" y="65" width="60" height="60" as="geometry" />
</mxCell>

<!-- AWS Cloud Container -->
<mxCell id="aws-cloud" value="AWS Cloud (Region: eu-central-1)" style="points=[[0,0],[0.25,0],[0.5,0],[0.75,0],[1,0],[1,0.25],[1,0.5],[1,0.75],[1,1],[0.75,1],[0.5,1],[0.25,1],[0,1],[0,0.75],[0,0.5],[0,0.25]];outlineConnect=0;gradientColor=none;html=1;whiteSpace=wrap;fontSize=14;fontStyle=1;container=1;pointerEvents=0;collapsible=0;recursiveResize=0;shape=mxgraph.aws4.group;grIcon=mxgraph.aws4.group_aws_cloud_alt;strokeColor=#232F3E;fillColor=#FAFAFA;verticalAlign=top;align=left;spacingLeft=30;fontColor=#232F3E;dashed=0;strokeWidth=2;" vertex="1" parent="1">
  <mxGeometry x="410" y="160" width="1150" height="820" as="geometry" />
</mxCell>

<!-- Regional AWS Services (Left inside AWS Cloud) -->
<!-- ECR (Fixed Official Icon) -->
<mxCell id="ecr" value="Amazon ECR&#xa;(Private Hardened Image)" style="shape=mxgraph.aws4.resourceIcon;resIcon=mxgraph.aws4.ecr;labelPosition=center;verticalLabelPosition=bottom;align=center;verticalAlign=top;strokeColor=#ffffff;fillColor=#ED7100;fontColor=#232F3E;fontSize=12;fontStyle=1;" vertex="1" parent="1">
  <mxGeometry x="460" y="340" width="60" height="60" as="geometry" />
</mxCell>

<!-- KMS -->
<mxCell id="kms" value="AWS KMS&#xa;(Encryption at Rest)" style="shape=mxgraph.aws4.resourceIcon;resIcon=mxgraph.aws4.key_management_service;labelPosition=center;verticalLabelPosition=bottom;align=center;verticalAlign=top;strokeColor=#ffffff;fillColor=#DD344C;fontColor=#232F3E;fontSize=12;fontStyle=1;" vertex="1" parent="1">
  <mxGeometry x="460" y="530" width="60" height="60" as="geometry" />
</mxCell>

<!-- Secrets Manager -->
<mxCell id="secrets" value="AWS Secrets Manager&#xa;(RCON Password)" style="shape=mxgraph.aws4.resourceIcon;resIcon=mxgraph.aws4.secrets_manager;labelPosition=center;verticalLabelPosition=bottom;align=center;verticalAlign=top;strokeColor=#ffffff;fillColor=#DD344C;fontColor=#232F3E;fontSize=12;fontStyle=1;" vertex="1" parent="1">
  <mxGeometry x="460" y="720" width="60" height="60" as="geometry" />
</mxCell>

<!-- VPC Box -->
<mxCell id="vpc" value="VPC (10.0.0.0/16) - Zero-Trust Segmented Network" style="points=[[0,0],[0.25,0],[0.5,0],[0.75,0],[1,0],[1,0.25],[1,0.5],[1,0.75],[1,1],[0.75,1],[0.5,1],[0.25,1],[0,1],[0,0.75],[0,0.5],[0,0.25]];outlineConnect=0;gradientColor=none;html=1;whiteSpace=wrap;fontSize=13;fontStyle=1;container=1;pointerEvents=0;collapsible=0;recursiveResize=0;shape=mxgraph.aws4.group;grIcon=mxgraph.aws4.group_vpc2;strokeColor=#8C4FFF;fillColor=#FFFFFF;verticalAlign=top;align=left;spacingLeft=30;fontColor=#8C4FFF;dashed=0;strokeWidth=2;" vertex="1" parent="1">
  <mxGeometry x="620" y="215" width="910" height="740" as="geometry" />
</mxCell>

<!-- Internet Gateway (Sitting on VPC Border) -->
<mxCell id="igw" value="Internet Gateway&#xa;(IGW)" style="shape=mxgraph.aws4.resourceIcon;resIcon=mxgraph.aws4.internet_gateway;labelPosition=center;verticalLabelPosition=bottom;align=center;verticalAlign=top;strokeColor=#ffffff;fillColor=#8C4FFF;fontColor=#232F3E;fontSize=11;fontStyle=1;" vertex="1" parent="1">
  <mxGeometry x="1043" y="188" width="55" height="55" as="geometry" />
</mxCell>

<!-- Availability Zone 1 (eu-central-1a) -->
<mxCell id="az1" value="Availability Zone: eu-central-1a" style="rounded=0;whiteSpace=wrap;html=1;verticalAlign=top;fillColor=none;strokeColor=#147EBA;strokeWidth=2;dashed=1;fontSize=12;fontStyle=1;fontColor=#147EBA;spacingTop=6;" vertex="1" parent="1">
  <mxGeometry x="650" y="280" width="400" height="500" as="geometry" />
</mxCell>

<!-- Availability Zone 2 (eu-central-1b) -->
<mxCell id="az2" value="Availability Zone: eu-central-1b" style="rounded=0;whiteSpace=wrap;html=1;verticalAlign=top;fillColor=none;strokeColor=#147EBA;strokeWidth=2;dashed=1;fontSize=12;fontStyle=1;fontColor=#147EBA;spacingTop=6;" vertex="1" parent="1">
  <mxGeometry x="1090" y="280" width="400" height="500" as="geometry" />
</mxCell>

<!-- Public Subnet A -->
<mxCell id="pub-sub-a" value="Public Subnet A (10.0.1.0/24)" style="rounded=0;whiteSpace=wrap;html=1;verticalAlign=top;fillColor=#E8F5E9;strokeColor=#2E7D32;strokeWidth=1.5;fontSize=11;fontStyle=1;fontColor=#1B5E20;spacingTop=5;" vertex="1" parent="1">
  <mxGeometry x="670" y="320" width="360" height="165" as="geometry" />
</mxCell>

<!-- Public Subnet B -->
<mxCell id="pub-sub-b" value="Public Subnet B (10.0.2.0/24)" style="rounded=0;whiteSpace=wrap;html=1;verticalAlign=top;fillColor=#E8F5E9;strokeColor=#2E7D32;strokeWidth=1.5;fontSize=11;fontStyle=1;fontColor=#1B5E20;spacingTop=5;" vertex="1" parent="1">
  <mxGeometry x="1110" y="320" width="360" height="165" as="geometry" />
</mxCell>

<!-- Network Load Balancer (Spanning across Public Subnets) -->
<mxCell id="nlb" value="Network Load Balancer (NLB)&#xa;TCP Port 25565 (Cross-Zone)" style="shape=mxgraph.aws4.resourceIcon;resIcon=mxgraph.aws4.network_load_balancer;labelPosition=center;verticalLabelPosition=bottom;align=center;verticalAlign=top;strokeColor=#ffffff;fillColor=#8C4FFF;fontColor=#232F3E;fontSize=12;fontStyle=1;" vertex="1" parent="1">
  <mxGeometry x="1040" y="355" width="60" height="60" as="geometry" />
</mxCell>

<!-- Single NAT Gateway (FinOps Optimized in Public Subnet A) -->
<mxCell id="nat-a" value="NAT Gateway&#xa;(Single FinOps NAT)" style="shape=mxgraph.aws4.resourceIcon;resIcon=mxgraph.aws4.nat_gateway;labelPosition=center;verticalLabelPosition=bottom;align=center;verticalAlign=top;strokeColor=#ffffff;fillColor=#8C4FFF;fontColor=#232F3E;fontSize=11;fontStyle=1;" vertex="1" parent="1">
  <mxGeometry x="730" y="360" width="55" height="55" as="geometry" />
</mxCell>

<!-- Private Subnet A -->
<mxCell id="priv-sub-a" value="Private Subnet A (10.0.10.0/24) - Zero Trust" style="rounded=0;whiteSpace=wrap;html=1;verticalAlign=top;fillColor=#E3F2FD;strokeColor=#1565C0;strokeWidth=1.5;fontSize=11;fontStyle=1;fontColor=#0D47A1;spacingTop=5;" vertex="1" parent="1">
  <mxGeometry x="670" y="520" width="360" height="230" as="geometry" />
</mxCell>

<!-- Private Subnet B -->
<mxCell id="priv-sub-b" value="Private Subnet B (10.0.20.0/24) - Zero Trust" style="rounded=0;whiteSpace=wrap;html=1;verticalAlign=top;fillColor=#E3F2FD;strokeColor=#1565C0;strokeWidth=1.5;fontSize=11;fontStyle=1;fontColor=#0D47A1;spacingTop=5;" vertex="1" parent="1">
  <mxGeometry x="1110" y="520" width="360" height="230" as="geometry" />
</mxCell>

<!-- Security Group Frame Active -->
<mxCell id="sg-a" value="Security Group (TCP 25565 from NLB Only)" style="rounded=1;whiteSpace=wrap;html=1;verticalAlign=top;fillColor=none;strokeColor=#D32F2F;strokeWidth=1.5;dashed=1;fontSize=10;fontStyle=1;fontColor=#C62828;spacingTop=3;" vertex="1" parent="1">
  <mxGeometry x="710" y="555" width="280" height="165" as="geometry" />
</mxCell>

<!-- Security Group Frame Standby -->
<mxCell id="sg-b" value="Security Group (TCP 25565 from NLB Only)" style="rounded=1;whiteSpace=wrap;html=1;verticalAlign=top;fillColor=none;strokeColor=#D32F2F;strokeWidth=1.5;dashed=1;fontSize=10;fontStyle=1;fontColor=#C62828;spacingTop=3;" vertex="1" parent="1">
  <mxGeometry x="1150" y="555" width="280" height="165" as="geometry" />
</mxCell>

<!-- ECS Fargate Active Task (AZ-A) -->
<mxCell id="ecs-active" value="ECS Fargate (Active Task)&#xa;Minecraft Non-Root (UID 1000)&#xa;Read-Only Root FS" style="shape=mxgraph.aws4.resourceIcon;resIcon=mxgraph.aws4.fargate;labelPosition=center;verticalLabelPosition=bottom;align=center;verticalAlign=top;strokeColor=#ffffff;fillColor=#ED7100;fontColor=#232F3E;fontSize=12;fontStyle=1;" vertex="1" parent="1">
  <mxGeometry x="820" y="590" width="60" height="60" as="geometry" />
</mxCell>

<!-- ECS Fargate Auto-Healing Standby (AZ-B) -->
<mxCell id="ecs-failover" value="ECS Fargate (Auto-Healing)&#xa;Standby Multi-AZ Target" style="shape=mxgraph.aws4.resourceIcon;resIcon=mxgraph.aws4.fargate;labelPosition=center;verticalLabelPosition=bottom;align=center;verticalAlign=top;strokeColor=#ffffff;fillColor=#ED7100;opacity=60;fontColor=#232F3E;fontSize=12;fontStyle=2;" vertex="1" parent="1">
  <mxGeometry x="1260" y="590" width="60" height="60" as="geometry" />
</mxCell>

<!-- Amazon EFS (Multi-AZ Persistent Storage) -->
<mxCell id="efs-box" value="Multi-AZ Encrypted Storage Layer (Prevents World Corruption via Single Active Writer)" style="rounded=1;whiteSpace=wrap;html=1;verticalAlign=top;fillColor=#E8F5E9;strokeColor=#2E7D32;strokeWidth=1.5;dashed=1;fontSize=11;fontStyle=1;fontColor=#1B5E20;spacingTop=4;" vertex="1" parent="1">
  <mxGeometry x="670" y="810" width="800" height="120" as="geometry" />
</mxCell>

<mxCell id="efs" value="Amazon EFS (/data World Persistence)&#xa;Mount Targets in AZ-A &amp; AZ-B" style="shape=mxgraph.aws4.resourceIcon;resIcon=mxgraph.aws4.elastic_file_system;labelPosition=center;verticalLabelPosition=bottom;align=center;verticalAlign=top;strokeColor=#ffffff;fillColor=#3F8624;fontColor=#232F3E;fontSize=12;fontStyle=1;" vertex="1" parent="1">
  <mxGeometry x="1040" y="832" width="55" height="55" as="geometry" />
</mxCell>

<!-- CONNECTIONS / ARROWS -->
<!-- Dev -> GitHub -->
<mxCell id="e1" style="edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;strokeWidth=2;strokeColor=#232F3E;" edge="1" parent="1" source="dev" target="github">
  <mxGeometry relative="1" as="geometry" />
</mxCell>
<!-- GitHub -> GHA -->
<mxCell id="e2" style="edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;strokeWidth=2;strokeColor=#232F3E;" edge="1" parent="1" source="github" target="gha">
  <mxGeometry relative="1" as="geometry" />
</mxCell>
<!-- GHA -> OIDC -->
<mxCell id="e3" style="edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;strokeWidth=2;strokeColor=#C62828;" edge="1" parent="1" source="gha" target="oidc">
  <mxGeometry relative="1" as="geometry" />
</mxCell>
<!-- GHA -> ECR (Push Image) -->
<mxCell id="e4" value="Push Image" style="edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;strokeWidth=2;strokeColor=#ED7100;fontStyle=1;fontSize=11;" edge="1" parent="1" source="gha" target="ecr">
  <mxGeometry relative="1" as="geometry" />
</mxCell>
<!-- OIDC -> VPC (Deploy Terraform) -->
<mxCell id="e5" value="Deploy IaC (OIDC)" style="edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;strokeWidth=2;dashed=1;strokeColor=#DD344C;fontStyle=1;fontSize=11;" edge="1" parent="1" source="oidc" target="vpc">
  <mxGeometry relative="1" as="geometry">
    <Array as="points">
      <mxPoint x="195" y="740" />
      <mxPoint x="390" y="740" />
      <mxPoint x="390" y="655" />
    </Array>
  </mxGeometry>
</mxCell>
<!-- Players -> IGW -->
<mxCell id="e6a" value="TCP 25565" style="edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;strokeWidth=2.5;strokeColor=#8C4FFF;fontStyle=1;fontSize=12;" edge="1" parent="1" source="players" target="igw">
  <mxGeometry relative="1" as="geometry" />
</mxCell>
<!-- IGW -> NLB -->
<mxCell id="e6b" style="edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;strokeWidth=2.5;strokeColor=#8C4FFF;" edge="1" parent="1" source="igw" target="nlb">
  <mxGeometry relative="1" as="geometry" />
</mxCell>
<!-- NLB -> ECS Active -->
<mxCell id="e7" value="Active Traffic" style="edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;strokeWidth=2;strokeColor=#8C4FFF;fontStyle=1;fontSize=11;" edge="1" parent="1" source="nlb" target="ecs-active">
  <mxGeometry relative="1" as="geometry" />
</mxCell>
<!-- NLB -> ECS Auto-Healing -->
<mxCell id="e8" value="Auto-Healing Failover" style="edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;strokeWidth=2;dashed=1;strokeColor=#8C4FFF;fontStyle=1;fontSize=11;" edge="1" parent="1" source="nlb" target="ecs-failover">
  <mxGeometry relative="1" as="geometry" />
</mxCell>
<!-- ECS Active -> NAT A (Outbound) -->
<mxCell id="e9" value="Outbound" style="edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;strokeWidth=1.5;strokeColor=#2E7D32;fontSize=10;fontStyle=1;" edge="1" parent="1" source="ecs-active" target="nat-a">
  <mxGeometry relative="1" as="geometry">
    <Array as="points">
      <mxPoint x="758" y="620" />
    </Array>
  </mxGeometry>
</mxCell>
<!-- ECR -> ECS Active (Pull Image) -->
<mxCell id="e10" value="Pull Image" style="edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;strokeWidth=2;strokeColor=#ED7100;fontStyle=1;fontSize=11;" edge="1" parent="1" source="ecr" target="ecs-active">
  <mxGeometry relative="1" as="geometry">
    <Array as="points">
      <mxPoint x="570" y="370" />
      <mxPoint x="570" y="605" />
    </Array>
  </mxGeometry>
</mxCell>
<!-- Secrets Manager -> ECS Active -->
<mxCell id="e11" value="Inject Secret" style="edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;strokeWidth=2;strokeColor=#DD344C;fontStyle=1;fontSize=11;" edge="1" parent="1" source="secrets" target="ecs-active">
  <mxGeometry relative="1" as="geometry">
    <Array as="points">
      <mxPoint x="570" y="750" />
      <mxPoint x="570" y="635" />
    </Array>
  </mxGeometry>
</mxCell>
<!-- KMS -> EFS -->
<mxCell id="e12" value="Encrypts EFS" style="edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;strokeWidth=2;strokeColor=#DD344C;fontStyle=1;fontSize=11;" edge="1" parent="1" source="kms" target="efs">
  <mxGeometry relative="1" as="geometry">
    <Array as="points">
      <mxPoint x="550" y="560" />
      <mxPoint x="550" y="860" />
    </Array>
  </mxGeometry>
</mxCell>
<!-- ECS Active <-> EFS -->
<mxCell id="e13" value="Mount /data" style="edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;strokeWidth=2;strokeColor=#3F8624;startArrow=classic;endArrow=classic;fontStyle=1;fontSize=11;" edge="1" parent="1" source="ecs-active" target="efs">
  <mxGeometry relative="1" as="geometry">
    <Array as="points">
      <mxPoint x="850" y="785" />
      <mxPoint x="1068" y="785" />
    </Array>
  </mxGeometry>
</mxCell>
```
